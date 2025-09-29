import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { Spinner1 } from "../index";
import { obtenerUsuariosAppConBilleteras, obtenerEstadisticasUsuariosApp } from "../supabase/crudUsuariosApp";
import { toast } from "sonner";
import { useNavigate } from "react-router-dom";

export function ClientesApp() {
  const navigate = useNavigate();
  const [filtro, setFiltro] = useState('');
  const [ordenarPor, setOrdenarPor] = useState('fecha_creacion');
  const [orden, setOrden] = useState('desc');
  const [soloDeudores, setSoloDeudores] = useState(false);
  const [imagenModal, setImagenModal] = useState({ isOpen: false, src: '', alt: '' });

  // Query para obtener usuarios con billeteras
  const { data: usuarios, isLoading: loadingUsuarios, error: errorUsuarios } = useQuery({
    queryKey: ["usuarios-app-con-billeteras"],
    queryFn: obtenerUsuariosAppConBilleteras,
    staleTime: 5 * 60 * 1000, // 5 minutos
  });

  // Query para obtener estadísticas
  const { data: estadisticas, isLoading: loadingStats } = useQuery({
    queryKey: ["estadisticas-usuarios-app"],
    queryFn: obtenerEstadisticasUsuariosApp,
    staleTime: 10 * 60 * 1000, // 10 minutos
  });

  if (loadingUsuarios || loadingStats) {
    return <Spinner1 />;
  }

  if (errorUsuarios) {
    return (
      <Container>
        <ErrorContainer>
          <Icon icon="material-symbols:error-outline" className="error-icon" />
          <h3>Error al cargar clientes</h3>
          <p>{errorUsuarios.message}</p>
        </ErrorContainer>
      </Container>
    );
  }

  // Filtrar y ordenar usuarios
  const usuariosFiltrados = usuarios?.filter(usuario => {
    const textoBusqueda = filtro.toLowerCase();
    const cumpleFiltroTexto = (
      usuario.nombres?.toLowerCase().includes(textoBusqueda) ||
      usuario.apellidos?.toLowerCase().includes(textoBusqueda) ||
      usuario.email?.toLowerCase().includes(textoBusqueda) ||
      usuario.nro_doc?.toLowerCase().includes(textoBusqueda) ||
      usuario.documento_identidad?.toLowerCase().includes(textoBusqueda)
    );
    
    const cumpleFiltroDeudores = soloDeudores ? 
      parseFloat(usuario.billeteras?.[0]?.deuda || 0) > 0 : true;
    
    return cumpleFiltroTexto && cumpleFiltroDeudores;
  }) || [];

  const usuariosOrdenados = [...usuariosFiltrados].sort((a, b) => {
    let valorA, valorB;
    
    switch (ordenarPor) {
      case 'saldo':
        valorA = parseFloat(a.billeteras?.[0]?.saldo || 0);
        valorB = parseFloat(b.billeteras?.[0]?.saldo || 0);
        break;
      case 'deuda':
        valorA = parseFloat(a.billeteras?.[0]?.deuda || 0);
        valorB = parseFloat(b.billeteras?.[0]?.deuda || 0);
        break;
      case 'nombre':
        valorA = `${a.nombres || ''} ${a.apellidos || ''}`.toLowerCase();
        valorB = `${b.nombres || ''} ${b.apellidos || ''}`.toLowerCase();
        break;
      case 'fecha_creacion':
        valorA = new Date(a.fecha_creacion);
        valorB = new Date(b.fecha_creacion);
        break;
      default:
        valorA = a[ordenarPor];
        valorB = b[ordenarPor];
    }

    if (orden === 'asc') {
      return valorA > valorB ? 1 : -1;
    } else {
      return valorA < valorB ? 1 : -1;
    }
  });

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
      month: 'short',
      day: 'numeric'
    });
  };

  const abrirImagenModal = (src, alt) => {
    setImagenModal({ isOpen: true, src, alt });
  };

  const cerrarImagenModal = () => {
    setImagenModal({ isOpen: false, src: '', alt: '' });
  };

  return (
    <Container>
      <Header>
        <Title>
          <Icon icon="material-symbols:people" />
          Clientes App Móvil
        </Title>
        <Subtitle>Gestión de usuarios registrados en la aplicación móvil</Subtitle>
        <ActionButton onClick={() => navigate('/configuracion/solicitudes-credito')}>
          <Icon icon="material-symbols:credit-card" />
          Solicitudes Crédito
        </ActionButton>
      </Header>

      {/* Estadísticas */}
      {estadisticas && (
        <StatsContainer>
          <StatCard>
            <Icon icon="material-symbols:people" className="stat-icon" />
            <div>
              <h3>{estadisticas.total}</h3>
              <p>Total Clientes</p>
            </div>
          </StatCard>
          <StatCard>
            <Icon icon="material-symbols:account-balance-wallet" className="stat-icon" />
            <div>
              <h3>{estadisticas.conBilletera}</h3>
              <p>Con Billetera</p>
            </div>
          </StatCard>
          <StatCard>
            <Icon icon="material-symbols:attach-money" className="stat-icon" />
            <div>
              <h3>{formatearSaldo(estadisticas.saldoTotal)}</h3>
              <p>Saldo Total</p>
            </div>
          </StatCard>
          <StatCard>
            <Icon icon="material-symbols:credit-card-off" className="stat-icon" />
            <div>
              <h3 className="deuda-total">{formatearSaldo(estadisticas.deudaTotal)}</h3>
              <p>Deuda Total</p>
            </div>
          </StatCard>
        </StatsContainer>
      )}

      {/* Filtros y búsqueda */}
      <FiltersContainer>
        <SearchContainer>
          <Icon icon="material-symbols:search" className="search-icon" />
          <input
            type="text"
            placeholder="Buscar por nombre, email, documento o cédula..."
            value={filtro}
            onChange={(e) => setFiltro(e.target.value)}
          />
        </SearchContainer>
        
        <SortContainer>
          <select value={ordenarPor} onChange={(e) => setOrdenarPor(e.target.value)}>
            <option value="fecha_creacion">Fecha de Registro</option>
            <option value="nombre">Nombre</option>
            <option value="saldo">Saldo</option>
            <option value="deuda">Deuda</option>
            <option value="email">Email</option>
          </select>
          <button 
            onClick={() => setOrden(orden === 'asc' ? 'desc' : 'asc')}
            className="sort-button"
          >
            <Icon icon={orden === 'asc' ? 'material-symbols:arrow-upward' : 'material-symbols:arrow-downward'} />
          </button>
        </SortContainer>
        
        <FilterDeudoresContainer>
          <button 
            className={`filter-button ${soloDeudores ? 'active' : ''}`}
            onClick={() => setSoloDeudores(!soloDeudores)}
          >
            <Icon icon="material-symbols:credit-card-off" />
            {soloDeudores ? 'Mostrar Todos' : 'Solo Deudores'}
          </button>
        </FilterDeudoresContainer>
      </FiltersContainer>

      {/* Lista de clientes */}
      <ClientsGrid>
        {usuariosOrdenados.map((usuario) => {
          const saldo = parseFloat(usuario.billeteras?.[0]?.saldo || 0);
          const deuda = parseFloat(usuario.billeteras?.[0]?.deuda || 0);
          const billetera = usuario.billeteras?.[0];
          
          return (
            <ClientCard key={usuario.id}>
              <ClientHeader>
                <AvatarContainer>
                  {usuario.foto_facial_url ? (
                    <img 
                      src={usuario.foto_facial_url} 
                      alt={`Foto de ${usuario.nombres || ''} ${usuario.apellidos || ''}`.trim() || 'Avatar'} 
                      onClick={() => abrirImagenModal(usuario.foto_facial_url, `${usuario.nombres || ''} ${usuario.apellidos || ''}`.trim() || 'Avatar')}
                      className="clickable-avatar"
                    />
                  ) : (
                    <div className="avatar-placeholder">
                      <Icon icon="material-symbols:person" />
                    </div>
                  )}
                  {usuario.verificado && (
                    <div className="verified-badge">
                      <Icon icon="material-symbols:verified" />
                    </div>
                  )}
                </AvatarContainer>
                
                <ClientInfo>
                  <h3>{`${usuario.nombres || ''} ${usuario.apellidos || ''}`.trim() || 'Sin nombre'}</h3>
                  <p className="email">{usuario.email}</p>
                  {usuario.nro_doc && (
                    <p className="document">Doc: {usuario.nro_doc}</p>
                  )}
                </ClientInfo>
              </ClientHeader>

              <ClientDetails>
                <DetailRow>
                  <Icon icon="material-symbols:account-balance-wallet" />
                  <span>Saldo:</span>
                  <strong className={saldo > 0 ? 'positive' : 'zero'}>
                    {formatearSaldo(saldo)}
                  </strong>
                </DetailRow>
                
                <DetailRow>
                  <Icon icon="material-symbols:credit-card-off" />
                  <span>Deuda:</span>
                  <strong className={deuda > 0 ? 'debt' : 'zero'}>
                    {formatearSaldo(deuda)}
                  </strong>
                </DetailRow>
                
                <DetailRow>
                  <Icon icon="material-symbols:calendar-today" />
                  <span>Registro:</span>
                  <span>{formatearFecha(usuario.fecha_creacion)}</span>
                </DetailRow>

                <DetailRow>
                  <Icon icon="material-symbols:location-on" />
                  <span>Ciudad:</span>
                  <span>{usuario.ciudad || 'No especificada'}</span>
                </DetailRow>

                <DetailRow>
                  <Icon icon="material-symbols:phone" />
                  <span>Teléfono:</span>
                  <span>{usuario.telefono || 'No especificado'}</span>
                </DetailRow>
              </ClientDetails>

              {/* Verificación facial */}
              {usuario.foto_facial_url && (
                <FacialVerification>
                  <Icon icon="material-symbols:face" />
                  <span>Verificación facial disponible</span>
                </FacialVerification>
              )}

              <ClientStatus>
                <StatusBadge className={usuario.estado === 'activo' ? 'active' : 'inactive'}>
                  {usuario.estado === 'activo' ? 'Activo' : 'Inactivo'}
                </StatusBadge>
                
                {billetera && (
                  <StatusBadge className={billetera.estado === 'activo' ? 'wallet-active' : 'wallet-inactive'}>
                    Billetera {billetera.estado}
                  </StatusBadge>
                )}
              </ClientStatus>

              <ClientActions>
                <VerMasButton onClick={() => navigate(`/configuracion/detalle-usuario/${usuario.id_auth_supabase}`)}>
                  <Icon icon="material-symbols:visibility" />
                  Ver más
                </VerMasButton>
              </ClientActions>
            </ClientCard>
          );
        })}
      </ClientsGrid>

      {usuariosOrdenados.length === 0 && (
        <EmptyState>
          <Icon icon="material-symbols:people-outline" className="empty-icon" />
          <h3>No se encontraron clientes</h3>
          <p>No hay usuarios que coincidan con los filtros aplicados</p>
        </EmptyState>
      )}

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
    </Container>
  );
}

const Container = styled.div`
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
  background-color: ${({ theme }) => theme.bgtotal};
  min-height: 100vh;
`;

const Header = styled.div`
  margin-bottom: 30px;
  text-align: center;
  position: relative;
`;

const Title = styled.h1`
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  color: ${({ theme }) => theme.text};
  font-size: 2.5rem;
  margin-bottom: 10px;
  
  svg {
    font-size: 2.5rem;
    color: #007bff;
  }
`;

const Subtitle = styled.p`
  color: ${({ theme }) => theme.colorsubtitlecard};
  font-size: 1.1rem;
  margin: 0;
`;

const ActionButton = styled.button`
  position: absolute;
  top: 0;
  right: 0;
  background: transparent;
  color: #6c757d;
  border: 2px solid #6c757d;
  border-radius: 8px;
  padding: 12px 20px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: all 0.2s ease;
  box-shadow: 0 2px 8px rgba(108, 117, 125, 0.2);

  &:hover {
    background: #6c757d;
    color: white;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(108, 117, 125, 0.3);
  }

  &:active {
    transform: translateY(0);
  }

  svg {
    font-size: 1.2rem;
  }

  @media (max-width: 768px) {
    position: static;
    margin-top: 20px;
    width: 100%;
    justify-content: center;
  }
`;

const StatsContainer = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
`;

const StatCard = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 15px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
  
  .stat-icon {
    font-size: 2rem;
    color: #007bff;
  }
  
  h3 {
    font-size: 1.8rem;
    margin: 0;
    color: ${({ theme }) => theme.text};
    
    &.deuda-total {
      color: #dc3545;
    }
  }
  
  p {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
`;

const FiltersContainer = styled.div`
  display: flex;
  gap: 20px;
  margin-bottom: 30px;
  flex-wrap: wrap;
  align-items: stretch;
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 15px;
  }
`;

const SearchContainer = styled.div`
  position: relative;
  flex: 1;
  min-width: 250px;
  max-width: 100%;
  
  @media (max-width: 768px) {
    min-width: 100%;
    max-width: 100%;
  }
  
  .search-icon {
    position: absolute;
    left: 12px;
    top: 50%;
    transform: translateY(-50%);
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 1.2rem;
    z-index: 1;
  }
  
  input {
    width: 100%;
    padding: 12px 12px 12px 45px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    font-size: 1rem;
    background: ${({ theme }) => theme.bgcards};
    color: ${({ theme }) => theme.text};
    box-sizing: border-box;
    
    &:focus {
      outline: none;
      border-color: #007bff;
    }
  }
`;

const SortContainer = styled.div`
  display: flex;
  gap: 10px;
  align-items: center;
  flex-shrink: 0;
  min-width: fit-content;
  
  @media (max-width: 768px) {
    width: 100%;
    justify-content: space-between;
  }
  
  select {
    padding: 12px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    background: ${({ theme }) => theme.bgcards};
    color: ${({ theme }) => theme.text};
    font-size: 1rem;
    min-width: 150px;
    
    @media (max-width: 768px) {
      flex: 1;
      min-width: auto;
    }
    
    &:focus {
      outline: none;
      border-color: #007bff;
    }
  }
  
  .sort-button {
    padding: 12px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    background: ${({ theme }) => theme.bgcards};
    color: ${({ theme }) => theme.text};
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: center;
    min-width: 48px;
    height: 48px;
    
    &:hover {
      border-color: #007bff;
    }
  }
`;

const FilterDeudoresContainer = styled.div`
  flex-shrink: 0;
  min-width: fit-content;
  
  @media (max-width: 768px) {
    width: 100%;
  }
  
  .filter-button {
    padding: 12px 16px;
    border: 2px solid #dc3545;
    border-radius: 8px;
    background: ${({ theme }) => theme.bgcards};
    color: #dc3545;
    cursor: pointer;
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 1rem;
    font-weight: 500;
    transition: all 0.2s ease;
    
    &:hover {
      background: #dc3545;
      color: white;
      transform: translateY(-1px);
    }
    
    &.active {
      background: #dc3545;
      color: white;
      box-shadow: 0 2px 8px rgba(220, 53, 69, 0.3);
    }
    
    svg {
      font-size: 1.2rem;
    }
    
    @media (max-width: 768px) {
      width: 100%;
      justify-content: center;
    }
  }
`;

const ClientsGrid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
`;

const ClientCard = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
  }
`;

const ClientHeader = styled.div`
  display: flex;
  gap: 15px;
  margin-bottom: 20px;
`;

const AvatarContainer = styled.div`
  position: relative;
  
  img {
    width: 60px;
    height: 60px;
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
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #e0e0e0;
    display: flex;
    align-items: center;
    justify-content: center;
    
    svg {
      font-size: 2rem;
      color: #666;
    }
  }
  
  .verified-badge {
    position: absolute;
    bottom: -2px;
    right: -2px;
    background: #28a745;
    color: white;
    border-radius: 50%;
    width: 20px;
    height: 20px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 0.8rem;
  }
`;

const ClientInfo = styled.div`
  flex: 1;
  
  h3 {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.2rem;
  }
  
  .email {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
  
  .document {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.8rem;
  }
`;

const ClientDetails = styled.div`
  margin-bottom: 20px;
`;

const DetailRow = styled.div`
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 8px;
  font-size: 0.9rem;
  
  svg {
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 1rem;
  }
  
  span {
    color: ${({ theme }) => theme.colorsubtitlecard};
  }
  
  strong {
    margin-left: auto;
    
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

const FacialVerification = styled.div`
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 12px;
  background: #e3f2fd;
  border-radius: 6px;
  margin-bottom: 15px;
  font-size: 0.9rem;
  color: #1976d2;
  
  svg {
    font-size: 1rem;
  }
`;

const ClientStatus = styled.div`
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
`;

const StatusBadge = styled.span`
  padding: 4px 8px;
  border-radius: 4px;
  font-size: 0.8rem;
  font-weight: 500;
  
  &.active {
    background: #d4edda;
    color: #155724;
  }
  
  &.inactive {
    background: #f8d7da;
    color: #721c24;
  }
  
  &.wallet-active {
    background: #d1ecf1;
    color: #0c5460;
  }
  
  &.wallet-inactive {
    background: #f5c6cb;
    color: #721c24;
  }
`;

const ClientActions = styled.div`
  margin-top: 15px;
  display: flex;
  justify-content: center;
`;

const VerMasButton = styled.button`
  display: flex;
  align-items: center;
  gap: 8px;
  background: #007bff;
  color: white;
  border: none;
  border-radius: 8px;
  padding: 10px 16px;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  box-shadow: 0 2px 8px rgba(0, 123, 255, 0.2);

  &:hover {
    background: #0056b3;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(0, 123, 255, 0.3);
  }

  &:active {
    transform: translateY(0);
  }

  svg {
    font-size: 1rem;
  }
`;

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
