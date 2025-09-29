import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { Spinner1 } from "../index";
import { toast } from "sonner";
import { obtenerSolicitudesCredito, aprobarSolicitudCredito, rechazarSolicitudCredito, obtenerTotalGastadoUsuariosAprobados, obtenerUsuariosConDeuda } from "../supabase/crudCreditos";
import { descargarExcelUsuariosConDeuda } from "../utils/ExcelUtils";

export function SolicitudesCredito() {
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const [filtro, setFiltro] = useState('');
  const [filtroEstado, setFiltroEstado] = useState('todos');
  const [solicitudSeleccionada, setSolicitudSeleccionada] = useState(null);
  const [modalAccion, setModalAccion] = useState(null); // 'aprobar' o 'rechazar'
  const [observaciones, setObservaciones] = useState('');
  const [montoAprobado, setMontoAprobado] = useState('');
  const [imagenModal, setImagenModal] = useState({ isOpen: false, src: '', alt: '' });
  const [descargandoExcel, setDescargandoExcel] = useState(false);

  // Query para obtener solicitudes de crédito
  const { data: solicitudes, isLoading, error } = useQuery({
    queryKey: ["solicitudes-credito"],
    queryFn: obtenerSolicitudesCredito,
    staleTime: 2 * 60 * 1000, // 2 minutos
  });

  // Query para obtener el total gastado por usuarios aprobados
  const { data: totalGastado, isLoading: isLoadingGastado } = useQuery({
    queryKey: ["total-gastado-usuarios-aprobados"],
    queryFn: obtenerTotalGastadoUsuariosAprobados,
    staleTime: 2 * 60 * 1000, // 2 minutos
  });

  // Mutación para aprobar solicitud
  const aprobarMutation = useMutation({
    mutationFn: ({ id, monto, observaciones }) => 
      aprobarSolicitudCredito(id, monto, observaciones),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["solicitudes-credito"] });
      queryClient.invalidateQueries({ queryKey: ["total-gastado-usuarios-aprobados"] });
      toast.success("Solicitud aprobada exitosamente");
      cerrarModal();
    },
    onError: (error) => {
      toast.error(`Error al aprobar solicitud: ${error.message}`);
    },
  });

  // Mutación para rechazar solicitud
  const rechazarMutation = useMutation({
    mutationFn: ({ id, observaciones }) => 
      rechazarSolicitudCredito(id, observaciones),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["solicitudes-credito"] });
      queryClient.invalidateQueries({ queryKey: ["total-gastado-usuarios-aprobados"] });
      toast.success("Solicitud rechazada exitosamente");
      cerrarModal();
    },
    onError: (error) => {
      toast.error(`Error al rechazar solicitud: ${error.message}`);
    },
  });

  if (isLoading) {
    return <Spinner1 />;
  }

  if (error) {
    return (
      <Container>
        <ErrorContainer>
          <Icon icon="material-symbols:error-outline" className="error-icon" />
          <h3>Error al cargar solicitudes</h3>
          <p>{error.message}</p>
        </ErrorContainer>
      </Container>
    );
  }

  // Filtrar solicitudes
  const solicitudesFiltradas = solicitudes?.filter(solicitud => {
    const cumpleFiltroTexto = filtro === '' || 
      solicitud.nombre_completo?.toLowerCase().includes(filtro.toLowerCase()) ||
      solicitud.cedula?.toLowerCase().includes(filtro.toLowerCase()) ||
      solicitud.dependencia?.toLowerCase().includes(filtro.toLowerCase());

    const cumpleFiltroEstado = filtroEstado === 'todos' || solicitud.estado === filtroEstado;

    return cumpleFiltroTexto && cumpleFiltroEstado;
  }) || [];

  const formatearFecha = (fecha) => {
    return new Date(fecha).toLocaleDateString('es-CO', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  const formatearMonto = (monto) => {
    const numero = parseFloat(monto || 0);
    return new Intl.NumberFormat('es-CO', {
      style: 'currency',
      currency: 'COP',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0
    }).format(numero);
  };

  const abrirModalAccion = (solicitud, accion) => {
    setSolicitudSeleccionada(solicitud);
    setModalAccion(accion);
    setObservaciones('');
    setMontoAprobado('');
  };

  const cerrarModal = () => {
    setSolicitudSeleccionada(null);
    setModalAccion(null);
    setObservaciones('');
    setMontoAprobado('');
  };

  const abrirImagenModal = (src, alt) => {
    setImagenModal({ isOpen: true, src, alt });
  };

  const cerrarImagenModal = () => {
    setImagenModal({ isOpen: false, src: '', alt: '' });
  };

  const descargarExcelDeudas = async () => {
    try {
      setDescargandoExcel(true);
      const usuariosConDeuda = await obtenerUsuariosConDeuda();
      
      if (usuariosConDeuda.length === 0) {
        toast.info('No hay usuarios con deuda para exportar');
        return;
      }
      
      descargarExcelUsuariosConDeuda(usuariosConDeuda);
      toast.success(`Excel descargado exitosamente con ${usuariosConDeuda.length} usuarios con deuda`);
    } catch (error) {
      console.error('Error descargando Excel:', error);
      toast.error('Error al descargar el archivo Excel');
    } finally {
      setDescargandoExcel(false);
    }
  };

  const confirmarAccion = () => {
    if (!solicitudSeleccionada) return;

    if (modalAccion === 'aprobar') {
      // Aprobar con crédito ilimitado (monto muy alto)
      aprobarMutation.mutate({
        id: solicitudSeleccionada.id,
        monto: 999999999, // Monto muy alto para simular ilimitado
        observaciones: observaciones
      });
    } else if (modalAccion === 'rechazar') {
      rechazarMutation.mutate({
        id: solicitudSeleccionada.id,
        observaciones: observaciones
      });
    }
  };

  const getEstadoColor = (estado) => {
    switch (estado) {
      case 'pendiente': return '#ffc107';
      case 'aprobado': return '#28a745';
      case 'rechazado': return '#dc3545';
      default: return '#6c757d';
    }
  };

  const getEstadoIcon = (estado) => {
    switch (estado) {
      case 'pendiente': return 'material-symbols:pending';
      case 'aprobado': return 'material-symbols:check-circle';
      case 'rechazado': return 'material-symbols:cancel';
      default: return 'material-symbols:help';
    }
  };

  return (
    <Container>
      <Header>
        <BackButton onClick={() => navigate('/configuracion/clientes-app')}>
          <Icon icon="material-symbols:arrow-back" />
          Volver a Clientes App
        </BackButton>
        <Title>
          <Icon icon="material-symbols:credit-card" />
          Solicitudes de Crédito
        </Title>
        <Subtitle>Gestión de solicitudes de crédito de usuarios de la app móvil</Subtitle>
        <DownloadButton 
          onClick={descargarExcelDeudas}
          disabled={descargandoExcel}
        >
          <Icon icon="material-symbols:download" />
          {descargandoExcel ? 'Descargando...' : 'Descargar Excel Deudas'}
        </DownloadButton>
      </Header>

      {/* Estadísticas */}
      <StatsContainer>
        <StatCard>
          <Icon icon="material-symbols:pending" className="stat-icon" />
          <div>
            <h3>{solicitudes?.filter(s => s.estado === 'pendiente').length || 0}</h3>
            <p>Pendientes</p>
          </div>
        </StatCard>
        <StatCard>
          <Icon icon="material-symbols:check-circle" className="stat-icon" />
          <div>
            <h3>{solicitudes?.filter(s => s.estado === 'aprobado').length || 0}</h3>
            <p>Aprobadas</p>
          </div>
        </StatCard>
        <StatCard>
          <Icon icon="material-symbols:cancel" className="stat-icon" />
          <div>
            <h3>{solicitudes?.filter(s => s.estado === 'rechazado').length || 0}</h3>
            <p>Rechazadas</p>
          </div>
        </StatCard>
        <StatCard>
          <Icon icon="material-symbols:attach-money" className="stat-icon" />
          <div>
            <h3>
              {isLoadingGastado ? (
                <Icon icon="material-symbols:loading" className="animate-spin" />
              ) : (
                formatearMonto(totalGastado || 0)
              )}
            </h3>
            <p>Total Gastado</p>
          </div>
        </StatCard>
      </StatsContainer>

      {/* Filtros */}
      <FiltersContainer>
        <SearchContainer>
          <Icon icon="material-symbols:search" className="search-icon" />
          <input
            type="text"
            placeholder="Buscar por nombre, cédula o dependencia..."
            value={filtro}
            onChange={(e) => setFiltro(e.target.value)}
          />
        </SearchContainer>
        
        <FilterSelect>
          <select value={filtroEstado} onChange={(e) => setFiltroEstado(e.target.value)}>
            <option value="todos">Todos los estados</option>
            <option value="pendiente">Pendientes</option>
            <option value="aprobado">Aprobadas</option>
            <option value="rechazado">Rechazadas</option>
          </select>
        </FilterSelect>
      </FiltersContainer>

      {/* Lista de solicitudes */}
      <SolicitudesGrid>
        {solicitudesFiltradas.map((solicitud) => (
          <SolicitudCard key={solicitud.id}>
            <SolicitudHeader>
              <AvatarContainer>
                {solicitud.foto_facial_url ? (
                  <img 
                    src={solicitud.foto_facial_url} 
                    alt={`Foto de ${solicitud.nombre_completo}`}
                    className="clickable-avatar"
                    onClick={() => abrirImagenModal(solicitud.foto_facial_url, solicitud.nombre_completo)}
                  />
                ) : (
                  <div className="avatar-placeholder">
                    <Icon icon="material-symbols:person" />
                  </div>
                )}
                <StatusBadge style={{ backgroundColor: getEstadoColor(solicitud.estado) }}>
                  <Icon icon={getEstadoIcon(solicitud.estado)} />
                  {solicitud.estado.charAt(0).toUpperCase() + solicitud.estado.slice(1)}
                </StatusBadge>
              </AvatarContainer>
              
              <SolicitudInfo>
                <h3>{solicitud.nombre_completo}</h3>
              </SolicitudInfo>
            </SolicitudHeader>

            <SolicitudDetails>
              <DetailRow>
                <Icon icon="material-symbols:phone-android" />
                <span>Teléfono:</span>
                <span>{solicitud.telefono}</span>
              </DetailRow>
              
              <DetailRow>
                <Icon icon="material-symbols:badge" />
                <span>Cédula:</span>
                <span>{solicitud.cedula}</span>
              </DetailRow>
              
              <DetailRow>
                <Icon icon="material-symbols:domain" />
                <span>Dependencia:</span>
                <span>{solicitud.dependencia}</span>
              </DetailRow>
              
              <DetailRow>
                <Icon icon="material-symbols:calendar-today" />
                <span>Solicitud:</span>
                <span>{formatearFecha(solicitud.fecha_solicitud)}</span>
              </DetailRow>

              {solicitud.fecha_aprobacion && (
                <DetailRow>
                  <Icon icon="material-symbols:check-circle" />
                  <span>Decisión:</span>
                  <span>{formatearFecha(solicitud.fecha_aprobacion)}</span>
                </DetailRow>
              )}

              <DetailRow>
                <Icon icon="material-symbols:credit-card-off" />
                <span>Deuda:</span>
                <strong className={solicitud.deuda > 0 ? 'deuda' : 'zero'}>
                  {formatearMonto(solicitud.deuda || 0)}
                </strong>
              </DetailRow>

            </SolicitudDetails>

            {/* Observaciones */}
            {solicitud.observaciones && (
              <ObservacionesSection>
                <Icon icon="material-symbols:note" />
                <span>Observaciones: {solicitud.observaciones}</span>
              </ObservacionesSection>
            )}

            {solicitud.estado === 'pendiente' && (
              <AccionesContainer>
                <AccionButton 
                  className="aprobar"
                  onClick={() => abrirModalAccion(solicitud, 'aprobar')}
                >
                  <Icon icon="material-symbols:check" />
                  Aprobar
                </AccionButton>
                <AccionButton 
                  className="rechazar"
                  onClick={() => abrirModalAccion(solicitud, 'rechazar')}
                >
                  <Icon icon="material-symbols:close" />
                  Rechazar
                </AccionButton>
              </AccionesContainer>
            )}
          </SolicitudCard>
        ))}
      </SolicitudesGrid>

      {solicitudesFiltradas.length === 0 && (
        <EmptyState>
          <Icon icon="material-symbols:credit-card-off" className="empty-icon" />
          <h3>No se encontraron solicitudes</h3>
          <p>No hay solicitudes que coincidan con los filtros aplicados</p>
        </EmptyState>
      )}

      {/* Modal de confirmación */}
      {modalAccion && solicitudSeleccionada && (
        <Modal onClick={cerrarModal}>
          <ModalContent onClick={(e) => e.stopPropagation()}>
            <ModalHeader>
              <h3>
                {modalAccion === 'aprobar' ? 'Aprobar Solicitud' : 'Rechazar Solicitud'}
              </h3>
              <CloseButton onClick={cerrarModal}>
                <Icon icon="material-symbols:close" />
              </CloseButton>
            </ModalHeader>

            <ModalBody>
              <SolicitudInfo>
                <p><strong>Cliente:</strong> {solicitudSeleccionada.nombre_completo}</p>
                <p><strong>Cédula:</strong> {solicitudSeleccionada.cedula}</p>
                <p><strong>Dependencia:</strong> {solicitudSeleccionada.dependencia}</p>
                <p><strong>Teléfono:</strong> {solicitudSeleccionada.telefono}</p>
              </SolicitudInfo>

              {modalAccion === 'aprobar' && (
                <InputGroup>
                  <label>Crédito ilimitado:</label>
                  <div style={{ 
                    padding: '10px', 
                    backgroundColor: '#e8f5e8', 
                    border: '1px solid #28a745', 
                    borderRadius: '4px',
                    color: '#155724'
                  }}>
                    ✅ El usuario tendrá crédito ilimitado para realizar compras
                  </div>
                </InputGroup>
              )}

              <InputGroup>
                <label>Observaciones:</label>
                <textarea
                  placeholder="Ingrese observaciones (opcional)"
                  value={observaciones}
                  onChange={(e) => setObservaciones(e.target.value)}
                  rows="3"
                />
              </InputGroup>
            </ModalBody>

            <ModalFooter>
              <Button className="cancelar" onClick={cerrarModal}>
                Cancelar
              </Button>
              <Button 
                className={modalAccion === 'aprobar' ? 'aprobar' : 'rechazar'}
                onClick={confirmarAccion}
                disabled={aprobarMutation.isPending || rechazarMutation.isPending}
              >
                {aprobarMutation.isPending || rechazarMutation.isPending ? (
                  <Spinner1 />
                ) : (
                  modalAccion === 'aprobar' ? 'Aprobar' : 'Rechazar'
                )}
              </Button>
            </ModalFooter>
          </ModalContent>
        </Modal>
      )}

      {/* Modal para ver imagen en grande */}
      {imagenModal.isOpen && (
        <ImageModal onClick={cerrarImagenModal}>
          <ImageModalContent onClick={(e) => e.stopPropagation()}>
            <ImageCloseButton onClick={cerrarImagenModal}>
              <Icon icon="material-symbols:close" />
            </ImageCloseButton>
            <img src={imagenModal.src} alt={imagenModal.alt} />
            <ModalTitle>{imagenModal.alt}</ModalTitle>
          </ImageModalContent>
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

const BackButton = styled.button`
  position: absolute;
  top: 0;
  left: 0;
  background: #6c757d;
  color: white;
  border: none;
  border-radius: 8px;
  padding: 12px 20px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: all 0.2s ease;
  box-shadow: 0 2px 8px rgba(108, 117, 125, 0.3);

  &:hover {
    background: #5a6268;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(108, 117, 125, 0.4);
  }

  svg {
    font-size: 1.2rem;
  }
`;

const DownloadButton = styled.button`
  position: absolute;
  top: 0;
  right: 0;
  background: #28a745;
  color: white;
  border: none;
  border-radius: 8px;
  padding: 12px 20px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: all 0.2s ease;
  box-shadow: 0 2px 8px rgba(40, 167, 69, 0.3);

  &:hover:not(:disabled) {
    background: #218838;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(40, 167, 69, 0.4);
  }

  &:disabled {
    background: #6c757d;
    cursor: not-allowed;
    opacity: 0.7;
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

const FilterSelect = styled.div`
  flex-shrink: 0;
  min-width: fit-content;
  
  @media (max-width: 768px) {
    width: 100%;
  }
  
  select {
    padding: 12px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    background: ${({ theme }) => theme.bgcards};
    color: ${({ theme }) => theme.text};
    font-size: 1rem;
    min-width: 200px;
    
    @media (max-width: 768px) {
      width: 100%;
      min-width: auto;
    }
    
    &:focus {
      outline: none;
      border-color: #007bff;
    }
  }
`;

const SolicitudesGrid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
  gap: 20px;
  
  @media (max-width: 768px) {
    grid-template-columns: 1fr;
  }
`;

const SolicitudCard = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  padding: 24px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
  border: 1px solid #f0f0f0;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
  }
`;

const SolicitudHeader = styled.div`
  display: flex;
  gap: 15px;
  margin-bottom: 20px;
  align-items: flex-start;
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
`;

const StatusBadge = styled.div`
  position: absolute;
  bottom: -8px;
  right: -8px;
  color: white;
  border-radius: 12px;
  padding: 4px 8px;
  font-size: 0.7rem;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 4px;
  white-space: nowrap;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
  border: 2px solid white;
  
  svg {
    font-size: 0.8rem;
  }
`;

const SolicitudInfo = styled.div`
  flex: 1;
  
  h3 {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.2rem;
  }
  
  .cedula {
    margin: 0 0 5px 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.9rem;
  }
  
  .dependencia {
    margin: 0;
    color: ${({ theme }) => theme.colorsubtitlecard};
    font-size: 0.8rem;
  }
`;

const SolicitudDetails = styled.div`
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
    
    &.monto {
      color: #28a745;
    }
    
    &.deuda {
      color: #dc3545;
    }
    
    &.zero {
      color: #6c757d;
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

const ObservacionesSection = styled.div`
  display: flex;
  align-items: flex-start;
  gap: 8px;
  padding: 8px 12px;
  background: #fff3cd;
  border-radius: 6px;
  margin-bottom: 15px;
  font-size: 0.9rem;
  color: #856404;
  
  svg {
    font-size: 1rem;
    flex-shrink: 0;
    margin-top: 2px;
  }
  
  span {
    flex: 1;
    line-height: 1.4;
  }
`;

const AccionesContainer = styled.div`
  display: flex;
  gap: 10px;
  justify-content: flex-end;
`;

const AccionButton = styled.button`
  padding: 8px 16px;
  border: none;
  border-radius: 6px;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 6px;
  transition: all 0.2s ease;
  
  &.aprobar {
    background: #28a745;
    color: white;
    
    &:hover {
      background: #218838;
    }
  }
  
  &.rechazar {
    background: #dc3545;
    color: white;
    
    &:hover {
      background: #c82333;
    }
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

const Modal = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  padding: 20px;
`;

const ModalContent = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 12px;
  width: 100%;
  max-width: 500px;
  max-height: 90vh;
  overflow-y: auto;
`;

const ModalHeader = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  border-bottom: 1px solid #e0e0e0;
  
  h3 {
    margin: 0;
    color: ${({ theme }) => theme.text};
    font-size: 1.3rem;
  }
`;

const CloseButton = styled.button`
  background: none;
  border: none;
  font-size: 1.5rem;
  cursor: pointer;
  color: ${({ theme }) => theme.colorsubtitlecard};
  padding: 5px;
  
  &:hover {
    color: ${({ theme }) => theme.text};
  }
`;

const ModalBody = styled.div`
  padding: 20px;
`;

const InputGroup = styled.div`
  margin-bottom: 20px;
  
  label {
    display: block;
    margin-bottom: 8px;
    color: ${({ theme }) => theme.text};
    font-weight: 500;
  }
  
  input, textarea {
    width: 100%;
    padding: 12px;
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
  
  textarea {
    resize: vertical;
    min-height: 80px;
  }
`;

const ModalFooter = styled.div`
  display: flex;
  gap: 10px;
  justify-content: flex-end;
  padding: 20px;
  border-top: 1px solid #e0e0e0;
`;

const Button = styled.button`
  padding: 12px 24px;
  border: none;
  border-radius: 8px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  
  &.cancelar {
    background: #6c757d;
    color: white;
    
    &:hover {
      background: #5a6268;
    }
  }
  
  &.aprobar {
    background: #28a745;
    color: white;
    
    &:hover {
      background: #218838;
    }
    
    &:disabled {
      background: #6c757d;
      cursor: not-allowed;
    }
  }
  
  &.rechazar {
    background: #dc3545;
    color: white;
    
    &:hover {
      background: #c82333;
    }
    
    &:disabled {
      background: #6c757d;
      cursor: not-allowed;
    }
  }
`;

const ImageModal = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.8);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10000;
  backdrop-filter: blur(5px);
`;

const ImageModalContent = styled.div`
  position: relative;
  max-width: 90vw;
  max-height: 90vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  
  img {
    max-width: 100%;
    max-height: 80vh;
    border-radius: 12px;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
    object-fit: contain;
  }
`;

const ImageCloseButton = styled.button`
  position: absolute;
  top: -40px;
  right: 0;
  background: rgba(255, 255, 255, 0.9);
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  font-size: 1.5rem;
  color: #333;
  transition: all 0.2s ease;
  
  &:hover {
    background: white;
    transform: scale(1.1);
  }
`;

const ModalTitle = styled.h3`
  color: white;
  margin-top: 20px;
  text-align: center;
  font-size: 1.2rem;
  font-weight: 500;
  text-shadow: 0 2px 4px rgba(0, 0, 0, 0.5);
`;
