import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { Spinner1 } from "../index";
import { obtenerUsuarioCompleto, cancelarDeudaUsuario } from "../supabase/crudUsuariosApp";
import { useParams, useNavigate } from "react-router-dom";
import { toast } from "sonner";
import { ModalCancelarDeuda } from "../components/ui/ModalCancelarDeuda";

export function DetalleUsuarioApp() {
  const { idUsuario } = useParams();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [tabActiva, setTabActiva] = useState('resumen');
  const [imagenModal, setImagenModal] = useState({ isOpen: false, src: '', alt: '' });
  const [modalCancelarDeuda, setModalCancelarDeuda] = useState(false);

  // Query para obtener información completa del usuario
  const { data: usuarioCompleto, isLoading, error } = useQuery({
    queryKey: ["usuario-completo", idUsuario],
    queryFn: () => obtenerUsuarioCompleto(idUsuario),
    staleTime: 5 * 60 * 1000, // 5 minutos
    enabled: !!idUsuario
  });

  // Mutación para cancelar deuda
  const cancelarDeudaMutation = useMutation({
    mutationFn: (montoAbono) => cancelarDeudaUsuario(idUsuario, montoAbono),
    onSuccess: (resultado) => {
      toast.success(resultado.mensaje);
      // Refrescar los datos del usuario
      queryClient.invalidateQueries(["usuario-completo", idUsuario]);
      setModalCancelarDeuda(false);
    },
    onError: (error) => {
      toast.error(error.message || "Error al cancelar la deuda");
    }
  });

  if (isLoading) {
    return <Spinner1 />;
  }

  if (error) {
    return (
      <Container>
        <ErrorContainer>
          <Icon icon="material-symbols:error-outline" className="error-icon" />
          <h3>Error al cargar información del usuario</h3>
          <p>{error.message}</p>
          <button onClick={() => navigate('/configuracion/clientes-app')}>
            Volver a Clientes
          </button>
        </ErrorContainer>
      </Container>
    );
  }

  if (!usuarioCompleto) {
    return (
      <Container>
        <ErrorContainer>
          <Icon icon="material-symbols:person-off" className="error-icon" />
          <h3>Usuario no encontrado</h3>
          <p>El usuario solicitado no existe o no se pudo cargar</p>
          <button onClick={() => navigate('/configuracion/clientes-app')}>
            Volver a Clientes
          </button>
        </ErrorContainer>
      </Container>
    );
  }

  const formatearSaldo = (saldo) => {
    const numero = parseFloat(saldo || 0);
    return new Intl.NumberFormat('es-CO', {
      style: 'currency',
      currency: 'COP',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0
    }).format(numero);
  };

  const formatearFecha = (fecha) => {
    return new Date(fecha).toLocaleDateString('es-CO', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  const formatearFechaCorta = (fecha) => {
    return new Date(fecha).toLocaleDateString('es-CO', {
      year: 'numeric',
      month: 'short',
      day: 'numeric'
    });
  };

  const formatearFechaSimple = (fecha) => {
    const date = new Date(fecha);
    const day = date.getDate().toString().padStart(2, '0');
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const year = date.getFullYear();
    return `${day}/${month}/${year}`;
  };

  const abrirImagenModal = (src, alt) => {
    setImagenModal({ isOpen: true, src, alt });
  };

  const cerrarImagenModal = () => {
    setImagenModal({ isOpen: false, src: '', alt: '' });
  };

  const tabs = [
    { id: 'resumen', label: 'Resumen', icon: 'material-symbols:dashboard' },
    { id: 'transacciones', label: 'Transacciones', icon: 'material-symbols:swap-horiz' },
    { id: 'compras', label: 'Compras', icon: 'material-symbols:shopping-cart' }
  ];

  return (
    <Container>
      {/* Header */}
      <Header>
        <HeaderTop>
          <BackButton onClick={() => navigate('/configuracion/clientes-app')}>
            <Icon icon="material-symbols:arrow-back" />
            Volver
          </BackButton>
          <Title>
            <Icon icon="material-symbols:person" />
            Detalle del Cliente
          </Title>
        </HeaderTop>

        {/* Información del usuario */}
        <UserInfoCard>
          <AvatarContainer>
            {usuarioCompleto.foto_facial_url ? (
              <img 
                src={usuarioCompleto.foto_facial_url} 
                alt={`Foto de ${usuarioCompleto.nombres || ''} ${usuarioCompleto.apellidos || ''}`.trim() || 'Avatar'} 
                onClick={() => abrirImagenModal(usuarioCompleto.foto_facial_url, `${usuarioCompleto.nombres || ''} ${usuarioCompleto.apellidos || ''}`.trim() || 'Avatar')}
                className="clickable-avatar"
              />
            ) : (
              <div className="avatar-placeholder">
                <Icon icon="material-symbols:person" />
              </div>
            )}
            {usuarioCompleto.verificado && (
              <div className="verified-badge">
                <Icon icon="material-symbols:verified" />
              </div>
            )}
          </AvatarContainer>
          
          <UserDetails>
            <h2>{`${usuarioCompleto.nombres || ''} ${usuarioCompleto.apellidos || ''}`.trim() || 'Sin nombre'}</h2>
            <p className="email">{usuarioCompleto.email}</p>
            {usuarioCompleto.nro_doc && (
              <p className="document">Documento: {usuarioCompleto.nro_doc}</p>
            )}
            <p className="telefono">Teléfono: {usuarioCompleto.telefono || 'No especificado'}</p>
            <p className="ciudad">Ciudad: {usuarioCompleto.ciudad || 'No especificada'}</p>
            <p className="registro">Registrado: {formatearFechaCorta(usuarioCompleto.fecha_creacion)}</p>
          </UserDetails>

          <WalletInfo>
            <WalletCard>
              <Icon icon="material-symbols:account-balance-wallet" />
              <div>
                <h3>Saldo</h3>
                <p className={parseFloat(usuarioCompleto.billeteras?.[0]?.saldo || 0) > 0 ? 'positive' : 'zero'}>
                  {formatearSaldo(usuarioCompleto.billeteras?.[0]?.saldo)}
                </p>
              </div>
            </WalletCard>
            <WalletCard>
              <Icon icon="material-symbols:credit-card-off" />
              <div>
                <h3>Deuda</h3>
                <p className={parseFloat(usuarioCompleto.billeteras?.[0]?.deuda || 0) > 0 ? 'debt' : 'zero'}>
                  {formatearSaldo(usuarioCompleto.billeteras?.[0]?.deuda)}
                </p>
              </div>
            </WalletCard>
            {parseFloat(usuarioCompleto.billeteras?.[0]?.deuda || 0) > 0 && (
              <CancelarDeudaButton onClick={() => setModalCancelarDeuda(true)}>
                <Icon icon="material-symbols:payments" />
                Cancelar Deuda
              </CancelarDeudaButton>
            )}
          </WalletInfo>
        </UserInfoCard>
      </Header>

      {/* Tabs */}
      <TabsContainer>
        {tabs.map(tab => (
          <TabButton
            key={tab.id}
            active={tabActiva === tab.id}
            onClick={() => setTabActiva(tab.id)}
          >
            <Icon icon={tab.icon} />
            {tab.label}
          </TabButton>
        ))}
      </TabsContainer>

      {/* Contenido de las tabs */}
      <TabContent>
        {tabActiva === 'resumen' && (
          <ResumenTab usuarioCompleto={usuarioCompleto} formatearSaldo={formatearSaldo} formatearFecha={formatearFecha} formatearFechaSimple={formatearFechaSimple} />
        )}
        
        {tabActiva === 'transacciones' && (
          <TransaccionesTab transacciones={usuarioCompleto.transacciones} formatearSaldo={formatearSaldo} formatearFecha={formatearFecha} />
        )}
        
        {tabActiva === 'compras' && (
          <ComprasTab compras={usuarioCompleto.compras} formatearSaldo={formatearSaldo} formatearFecha={formatearFecha} />
        )}
      </TabContent>

      {/* Modal para ver imagen en grande */}
      {imagenModal.isOpen && (
        <ImageModal onClick={cerrarImagenModal}>
          <ModalContent onClick={(e) => e.stopPropagation()}>
            <CloseButton onClick={cerrarImagenModal}>
              <Icon icon="material-symbols:close" />
            </CloseButton>
            <img src={imagenModal.src} alt={imagenModal.alt} />
            <ModalTitle>{imagenModal.alt}</ModalTitle>
          </ModalContent>
        </ImageModal>
      )}

      {/* Modal para cancelar deuda */}
      <ModalCancelarDeuda
        isOpen={modalCancelarDeuda}
        onClose={() => setModalCancelarDeuda(false)}
        deudaActual={parseFloat(usuarioCompleto?.billeteras?.[0]?.deuda || 0)}
        onCancelarDeuda={cancelarDeudaMutation.mutate}
        isLoading={cancelarDeudaMutation.isPending}
      />
    </Container>
  );
}

// Componente para la tab de Resumen
function ResumenTab({ usuarioCompleto, formatearSaldo, formatearFecha, formatearFechaSimple }) {
  const { estadisticas } = usuarioCompleto;

  return (
    <ResumenContainer>
      <StatsGrid>
        <StatCard>
          <Icon icon="material-symbols:swap-horiz" className="stat-icon" />
          <div>
            <h3>{estadisticas.totalTransacciones}</h3>
            <p>Total Transacciones</p>
          </div>
        </StatCard>
        
        <StatCard>
          <Icon icon="material-symbols:shopping-cart" className="stat-icon" />
          <div>
            <h3>{estadisticas.totalCompras}</h3>
            <p>Total Compras</p>
          </div>
        </StatCard>
        
        <StatCard>
          <Icon icon="material-symbols:attach-money" className="stat-icon" />
          <div>
            <h3>{formatearSaldo(estadisticas.montoTotalGastado)}</h3>
            <p>Total Gastado</p>
          </div>
        </StatCard>
        
        <StatCard>
          <Icon icon="material-symbols:credit-card" className="stat-icon" />
          <div>
            <h3>{formatearSaldo(estadisticas.montoTotalCredito)}</h3>
            <p>Gastado a Crédito</p>
          </div>
        </StatCard>
        
        <StatCard>
          <Icon icon="material-symbols:account-balance-wallet" className="stat-icon" />
          <div>
            <h3>{formatearSaldo(estadisticas.montoTotalNormal)}</h3>
            <p>Gastado Normal</p>
          </div>
        </StatCard>
        
        <StatCard>
          <Icon icon="material-symbols:schedule" className="stat-icon" />
          <div>
            <h3>{estadisticas.ultimaCompra ? formatearFechaSimple(estadisticas.ultimaCompra) : 'N/A'}</h3>
            <p>Última Compra</p>
          </div>
        </StatCard>
      </StatsGrid>

      <RecentActivity>
        <h3>Actividad Reciente</h3>
        <ActivityList>
          {usuarioCompleto.transacciones.todas.slice(0, 5).map((transaccion, index) => (
            <ActivityItem key={index}>
              <Icon icon={transaccion.tipo === 'pago' ? 'material-symbols:shopping-cart' : 
                         transaccion.tipo === 'recarga' ? 'material-symbols:add' : 
                         'material-symbols:credit-card'} />
              <div>
                <p>{transaccion.descripcion}</p>
                <span>{formatearFecha(transaccion.fecha)}</span>
              </div>
              <span className={transaccion.monto < 0 ? 'negative' : 'positive'}>
                {formatearSaldo(Math.abs(transaccion.monto))}
              </span>
            </ActivityItem>
          ))}
        </ActivityList>
      </RecentActivity>
    </ResumenContainer>
  );
}

// Componente para la tab de Transacciones
function TransaccionesTab({ transacciones, formatearSaldo, formatearFecha }) {
  const [filtroTipo, setFiltroTipo] = useState('todas');

  const transaccionesFiltradas = filtroTipo === 'todas' ? transacciones.todas :
                                filtroTipo === 'normales' ? transacciones.normales :
                                transacciones.credito;

  return (
    <TransaccionesContainer>
      <FiltrosContainer>
        <FiltroButton 
          active={filtroTipo === 'todas'} 
          onClick={() => setFiltroTipo('todas')}
        >
          Todas ({transacciones.todas.length})
        </FiltroButton>
        <FiltroButton 
          active={filtroTipo === 'normales'} 
          onClick={() => setFiltroTipo('normales')}
        >
          Normales ({transacciones.normales.length})
        </FiltroButton>
        <FiltroButton 
          active={filtroTipo === 'credito'} 
          onClick={() => setFiltroTipo('credito')}
        >
          Crédito ({transacciones.credito.length})
        </FiltroButton>
      </FiltrosContainer>

      <TransaccionesList>
        {transaccionesFiltradas.map((transaccion, index) => (
          <TransaccionItem key={index}>
            <TransaccionIcon>
              <Icon icon={transaccion.tipo === 'pago' ? 'material-symbols:shopping-cart' : 
                         transaccion.tipo === 'recarga' ? 'material-symbols:add' : 
                         'material-symbols:credit-card'} />
            </TransaccionIcon>
            <TransaccionInfo>
              <h4>{transaccion.descripcion}</h4>
              <p>{formatearFecha(transaccion.fecha)}</p>
              {transaccion.ventas && (
                <p className="venta-info">Compra #{transaccion.ventas.nro_comprobante}</p>
              )}
            </TransaccionInfo>
            <TransaccionMonto className={transaccion.monto < 0 ? 'negative' : 'positive'}>
              {transaccion.monto < 0 ? '-' : '+'}{formatearSaldo(Math.abs(transaccion.monto))}
            </TransaccionMonto>
          </TransaccionItem>
        ))}
      </TransaccionesList>

      {transaccionesFiltradas.length === 0 && (
        <EmptyState>
          <Icon icon="material-symbols:swap-horiz" className="empty-icon" />
          <h3>No hay transacciones</h3>
          <p>No se encontraron transacciones para este filtro</p>
        </EmptyState>
      )}
    </TransaccionesContainer>
  );
}

// Componente para la tab de Compras
function ComprasTab({ compras, formatearSaldo, formatearFecha }) {
  const [filtroTipo, setFiltroTipo] = useState('todas');

  const comprasFiltradas = filtroTipo === 'todas' ? compras.todas :
                         filtroTipo === 'normales' ? compras.normales :
                         compras.credito;

  return (
    <ComprasContainer>
      <FiltrosContainer>
        <FiltroButton 
          $active={filtroTipo === 'todas'} 
          onClick={() => setFiltroTipo('todas')}
        >
          Todas ({compras.todas.length})
        </FiltroButton>
        <FiltroButton 
          $active={filtroTipo === 'normales'} 
          onClick={() => setFiltroTipo('normales')}
        >
          Normales ({compras.normales.length})
        </FiltroButton>
        <FiltroButton 
          $active={filtroTipo === 'credito'} 
          onClick={() => setFiltroTipo('credito')}
        >
          Crédito ({compras.credito.length})
        </FiltroButton>
      </FiltrosContainer>

      <ComprasList>
        {comprasFiltradas.map((compra, index) => (
          <CompraItem key={index}>
            <CompraHeader>
              <div>
                <h4>Compra #{compra.nro_comprobante}</h4>
                <p>{formatearFecha(compra.fecha)}</p>
              </div>
              <CompraMonto>{formatearSaldo(compra.monto_total)}</CompraMonto>
            </CompraHeader>
            
            <CompraDetalles>
              <h5>Productos:</h5>
              {compra.detalle_venta?.map((detalle, detalleIndex) => (
                <DetalleProducto key={detalleIndex}>
                  <span className="cantidad">{detalle.cantidad}x</span>
                  <span className="producto">{detalle.productos?.nombre || detalle.descripcion}</span>
                  <span className="precio">{formatearSaldo(detalle.total)}</span>
                </DetalleProducto>
              ))}
            </CompraDetalles>
            
            <CompraFooter>
              <span className={`tipo-pago ${filtroTipo === 'credito' ? 'credito' : 'normal'}`}>
                {filtroTipo === 'credito' ? 'A Crédito' : 'Pago Normal'}
              </span>
              <span className="vendedor">
                ID Compra: {compra.id}
              </span>
            </CompraFooter>
          </CompraItem>
        ))}
      </ComprasList>

      {comprasFiltradas.length === 0 && (
        <EmptyState>
          <Icon icon="material-symbols:shopping-cart" className="empty-icon" />
          <h3>No hay compras</h3>
          <p>No se encontraron compras para este filtro</p>
        </EmptyState>
      )}
    </ComprasContainer>
  );
}

// Estilos 
const Container = styled.div`
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
  background-color: ${({ theme }) => theme.bgtotal};
  min-height: 100vh;
`;

const Header = styled.div`
  margin-bottom: 30px;
`;

const HeaderTop = styled.div`
  display: flex;
  align-items: center;
  gap: 20px;
  margin-bottom: 20px;
`;

const BackButton = styled.button`
  display: flex;
  align-items: center;
  gap: 8px;
  background: transparent;
  color: #6c757d;
  border: 2px solid #6c757d;
  border-radius: 8px;
  padding: 10px 16px;
  font-size: 1rem;
  cursor: pointer;
  transition: all 0.2s ease;

  &:hover {
    background: #6c757d;
    color: white;
  }

  svg {
    font-size: 1.2rem;
  }
`;

const Title = styled.h1`
  display: flex;
  align-items: center;
  gap: 10px;
  color: ${({ theme }) => theme.text};
  font-size: 2rem;
  margin: 0;
  
  svg {
    font-size: 2rem;
    color: #007bff;
  }
`;

const UserInfoCard = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 30px;
  display: flex;
  gap: 30px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 20px;
  }
`;

const AvatarContainer = styled.div`
  position: relative;
  flex-shrink: 0;
  
  img {
    width: 100px;
    height: 100px;
    border-radius: 50%;
    object-fit: cover;
    
    &.clickable-avatar {
      cursor: pointer;
      transition: transform 0.2s ease, box-shadow 0.2s ease;
      
      &:hover {
        transform: scale(1.05);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
      }
    }
  }
  
  .avatar-placeholder {
    width: 100px;
    height: 100px;
    border-radius: 50%;
    background: #e0e0e0;
    display: flex;
    align-items: center;
    justify-content: center;
    
    svg {
      font-size: 3rem;
      color: #666;
    }
  }
  
  .verified-badge {
    position: absolute;
    bottom: 5px;
    right: 5px;
    background: #28a745;
    color: white;
    border-radius: 50%;
    width: 30px;
    height: 30px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1rem;
  }
`;

const UserDetails = styled.div`
  flex: 1;
  
  h2 {
    margin: 0 0 10px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.8rem;
  }
  
  p {
    margin: 0 0 8px 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 1rem;
    
    &.email {
      font-weight: 500;
      color: #007bff;
    }
  }
`;

const WalletInfo = styled.div`
  display: flex;
  flex-direction: column;
  gap: 15px;
  flex-shrink: 0;
`;

const WalletCard = styled.div`
  background: #f8f9fa;
  border-radius: 8px;
  padding: 15px;
  display: flex;
  align-items: center;
  gap: 12px;
  min-width: 150px;
  
  svg {
    font-size: 1.5rem;
    color: #007bff;
  }
  
  h3 {
    margin: 0 0 5px 0;
    font-size: 0.9rem;
    color: ${({ theme }) => theme.colorsubtitlecard};
  }
  
  p {
    margin: 0;
    font-size: 1.1rem;
    font-weight: 600;
    
    &.positive {
      color: #28a745;
    }
    
    &.zero {
      color: #6c757d;
    }
    
    &.debt {
      color: #dc3545;
    }
  }
`;

const CancelarDeudaButton = styled.button`
  margin-top: 15px;
  padding: 12px 20px;
  background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
  color: white;
  border: none;
  border-radius: 12px;
  font-size: 0.9rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  display: flex;
  align-items: center;
  gap: 8px;
  position: relative;
  overflow: hidden;
  box-shadow: 0 6px 16px rgba(220, 53, 69, 0.35);
  text-transform: uppercase;
  letter-spacing: 0.5px;
  width: 100%;
  justify-content: center;
  min-height: 48px;

  /* Efecto de brillo animado */
  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: -100%;
    width: 100%;
    height: 100%;
    background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
    transition: left 0.5s;
  }

  &:hover {
    background: linear-gradient(135deg, #c82333 0%, #a71e2a 100%);
    transform: translateY(-3px) scale(1.03);
    box-shadow: 0 12px 24px rgba(220, 53, 69, 0.45);
    
    &::before {
      left: 100%;
    }
  }

  &:active {
    transform: translateY(-1px) scale(1.01);
    box-shadow: 0 6px 16px rgba(220, 53, 69, 0.35);
  }

  &:focus {
    outline: none;
    box-shadow: 0 0 0 3px rgba(220, 53, 69, 0.3);
  }

  svg {
    font-size: 1.1rem;
    filter: drop-shadow(0 1px 2px rgba(0, 0, 0, 0.2));
    transition: transform 0.3s ease;
  }

  &:hover svg {
    transform: scale(1.15) rotate(5deg);
  }

  /* Animación de pulso para llamar la atención */
  animation: pulse-glow 2s infinite;

  @keyframes pulse-glow {
    0%, 100% {
      box-shadow: 0 6px 16px rgba(220, 53, 69, 0.35);
    }
    50% {
      box-shadow: 0 6px 16px rgba(220, 53, 69, 0.55);
    }
  }

  /* Responsive */
  @media (max-width: 768px) {
    padding: 10px 16px;
    font-size: 0.85rem;
    gap: 6px;
    min-height: 44px;
    
    svg {
      font-size: 1rem;
    }
  }
`;

const TabsContainer = styled.div`
  display: flex;
  gap: 10px;
  margin-bottom: 30px;
  border-bottom: 2px solid #e0e0e0;
  
  @media (max-width: 768px) {
    flex-wrap: wrap;
  }
`;

const TabButton = styled.button.withConfig({
  shouldForwardProp: (prop) => prop !== 'active',
})`
  display: flex;
  align-items: center;
  gap: 8px;
  background: transparent;
  color: ${({ theme }) => theme.colorsubtitlecard};
  border: none;
  border-bottom: 3px solid transparent;
  padding: 15px 20px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  
  ${({ active }) => active && `
    color: #007bff;
    border-bottom-color: #007bff;
  `}
  
  &:hover {
    color: #007bff;
  }
  
  svg {
    font-size: 1.2rem;
  }
`;

// Estilos para ResumenTab
const ResumenContainer = styled.div`
  display: flex;
  flex-direction: column;
  gap: 30px;
`;

const StatsGrid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
`;

const StatCard = styled.div`
  background: #f8f9fa;
  border-radius: 12px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 15px;
  
  .stat-icon {
    font-size: 2rem;
    color: #007bff;
  }
  
  h3 {
    font-size: 1.8rem;
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.text};
  }
  
  p {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
`;

const RecentActivity = styled.div`
  h3 {
    margin: 0 0 20px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.3rem;
  }
`;

const ActivityList = styled.div`
  display: flex;
  flex-direction: column;
  gap: 15px;
`;

const ActivityItem = styled.div`
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 15px;
  background: #f8f9fa;
  border-radius: 8px;
  
  svg {
    font-size: 1.5rem;
    color: #007bff;
  }
  
  div {
    flex: 1;
    
    p {
      margin: 0 0 5px 0;
      color: ${({ theme }) => theme.text};
      font-weight: 500;
    }
    
    span {
      color: ${({ theme }) => theme.colorsubtitlecard};
      font-size: 0.9rem;
    }
  }
  
  span {
    font-weight: 600;
    
    &.positive {
      color: #28a745;
    }
    
    &.negative {
      color: #dc3545;
    }
  }
`;

// Estilos para TransaccionesTab
const TransaccionesContainer = styled.div`
  display: flex;
  flex-direction: column;
  gap: 20px;
`;

const FiltrosContainer = styled.div`
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
`;

const FiltroButton = styled.button`
  padding: 10px 16px;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  background: ${({ theme }) => theme.bgcards};
  color: ${({ theme }) => theme.text};
  cursor: pointer;
  font-size: 0.9rem;
  font-weight: 500;
  transition: all 0.2s ease;
  
  ${({ $active }) => $active && `
    border-color: #007bff;
    background: #007bff;
    color: white;
  `}
  
  &:hover {
    border-color: #007bff;
  }
`;

const TransaccionesList = styled.div`
  display: flex;
  flex-direction: column;
  gap: 15px;
`;

const TransaccionItem = styled.div`
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 20px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #007bff;
`;

const TransaccionIcon = styled.div`
  svg {
    font-size: 1.5rem;
    color: #007bff;
  }
`;

const TransaccionInfo = styled.div`
  flex: 1;
  
  h4 {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1rem;
  }
  
  p {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
    
    &.venta-info {
      color: #007bff;
      font-weight: 500;
    }
  }
`;

const TransaccionMonto = styled.div`
  font-size: 1.1rem;
  font-weight: 600;
  
  &.positive {
    color: #28a745;
  }
  
  &.negative {
    color: #dc3545;
  }
`;

// Estilos para ComprasTab
const ComprasContainer = styled.div`
  display: flex;
  flex-direction: column;
  gap: 20px;
`;

const ComprasList = styled.div`
  display: flex;
  flex-direction: column;
  gap: 20px;
`;

const CompraItem = styled.div`
  background: #f8f9fa;
  border-radius: 8px;
  padding: 20px;
  border-left: 4px solid #28a745;
`;

const CompraHeader = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 15px;
  
  h4 {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.1rem;
  }
  
  p {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
`;

const CompraMonto = styled.div`
  font-size: 1.2rem;
  font-weight: 600;
  color: #28a745;
`;

const CompraDetalles = styled.div`
  margin-bottom: 15px;
  
  h5 {
    margin: 0 0 10px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1rem;
  }
`;

const DetalleProducto = styled.div`
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 0;
  border-bottom: 1px solid #e0e0e0;
  
  &:last-child {
    border-bottom: none;
  }
  
  .cantidad {
    font-weight: 600;
    color: #007bff;
    min-width: 40px;
  }
  
  .producto {
    flex: 1;
    color: ${({ theme }) => theme.text};
  }
  
  .precio {
    font-weight: 600;
    color: #28a745;
  }
`;

const CompraFooter = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  
  .tipo-pago {
    padding: 4px 8px;
    border-radius: 4px;
    font-size: 0.8rem;
    font-weight: 500;
    
    &.normal {
      background: #d4edda;
      color: #155724;
    }
    
    &.credito {
      background: #f8d7da;
      color: #721c24;
    }
  }
  
  .vendedor {
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
`;

const TabContent = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 30px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
`;

// Estilos comunes
const EmptyState = styled.div`
  text-align: center;
  padding: 60px 20px;
  
  .empty-icon {
    font-size: 4rem;
    color: ${({ theme }) => theme.colorsubtitlecard};
    margin-bottom: 20px;
  }
  
  h3 {
    color: ${({ theme }) => theme.text};
    margin-bottom: 10px;
  }
  
  p {
    color: ${({ theme }) => theme.colorsubtitlecard};
  }
`;

const ErrorContainer = styled.div`
  text-align: center;
  padding: 60px 20px;
  
  .error-icon {
    font-size: 4rem;
    color: #dc3545;
    margin-bottom: 20px;
  }
  
  h3 {
    color: ${({ theme }) => theme.text};
    margin-bottom: 10px;
  }
  
  p {
    color: ${({ theme }) => theme.colorsubtitlecard};
    margin-bottom: 20px;
  }
  
  button {
    background: #007bff;
    color: white;
    border: none;
    border-radius: 8px;
    padding: 12px 24px;
    font-size: 1rem;
    cursor: pointer;
    transition: background 0.2s ease;
    
    &:hover {
      background: #0056b3;
    }
  }
`;

const ImageModal = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.8);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  padding: 20px;
  cursor: pointer;
`;

const ModalContent = styled.div`
  position: relative;
  max-width: 90vw;
  max-height: 90vh;
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  align-items: center;
  cursor: default;
  
  img {
    max-width: 100%;
    max-height: 70vh;
    object-fit: contain;
    border-radius: 8px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  }
`;

const CloseButton = styled.button`
  position: absolute;
  top: 10px;
  right: 10px;
  background: rgba(0, 0, 0, 0.5);
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: white;
  font-size: 1.5rem;
  transition: background 0.2s ease;
  
  &:hover {
    background: rgba(0, 0, 0, 0.7);
  }
`;

const ModalTitle = styled.h3`
  margin: 15px 0 0 0;
  color: ${({ theme }) => theme.text};
  font-size: 1.2rem;
  text-align: center;
  max-width: 100%;
  word-wrap: break-word;
`;
