import styled from "styled-components";
import { useState, useEffect, useRef } from "react";
import { Icon } from "@iconify/react/dist/iconify.js";
import { Btn1 } from "../moleculas/Btn1";
import { InputText } from "../organismos/formularios/InputText";
import { toast } from "sonner";
import { buscarUsuarioPorUid, buscarBilleteraDirecta } from "../../supabase/crudBilleteraAppMovil";
import { verificarCreditoAprobado, cobrarConCredito } from "../../supabase/crudCreditoPOS";

// Modal para confirmación de crédito
const ModalCredito = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.7);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10000;
`;

const ModalContent = styled.div`
  background: white;
  border-radius: 20px;
  padding: 32px;
  max-width: 450px;
  width: 90%;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
  text-align: center;
`;

const Titulo = styled.h2`
  font-size: 24px;
  font-weight: 700;
  color: #1E3A8A;
  margin: 0 0 16px 0;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
`;

const Descripcion = styled.div`
  background: #F8FAFC;
  border-radius: 12px;
  padding: 20px;
  margin: 20px 0;
  border-left: 4px solid #3B82F6;
`;

const InfoRow = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin: 8px 0;
  font-size: 16px;
`;

const InfoLabel = styled.span`
  font-weight: 600;
  color: #374151;
`;

const InfoValor = styled.span`
  font-weight: 700;
  color: #1F2937;
`;

const BotonesContainer = styled.div`
  display: flex;
  gap: 16px;
  margin-top: 24px;
`;

const BotonCredito = styled.button`
  flex: 1;
  background: linear-gradient(135deg, #10B981, #059669);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 16px 24px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(16, 185, 129, 0.4);
  }
`;

const BotonCancelar = styled.button`
  flex: 1;
  background: #F3F4F6;
  color: #6B7280;
  border: 2px solid #E5E7EB;
  border-radius: 12px;
  padding: 16px 24px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  
  &:hover {
    background: #E5E7EB;
    color: #374151;
  }
`;

// Modal para saldo insuficiente
const ModalSaldoInsuficiente = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.7);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10000;
`;

const ModalContentError = styled.div`
  background: white;
  border-radius: 20px;
  padding: 32px;
  max-width: 450px;
  width: 90%;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
  text-align: center;
`;

const TituloError = styled.h2`
  font-size: 24px;
  font-weight: 700;
  color: #DC2626;
  margin: 0 0 16px 0;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
`;

const DescripcionError = styled.div`
  background: #FEF2F2;
  border-radius: 12px;
  padding: 20px;
  margin: 20px 0;
  border-left: 4px solid #DC2626;
`;

const BotonCerrar = styled.button`
  width: 100%;
  background: linear-gradient(135deg, #DC2626, #B91C1C);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 16px 24px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  margin-top: 24px;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(220, 38, 38, 0.4);
  }
`;

export const ModalValidacionAppMovil = ({ 
  isOpen, 
  onClose, 
  onConfirm, 
  montoTotal, 
  isLoading = false,
  uidInicial = ""
}) => {
  const [uidCliente, setUidCliente] = useState(uidInicial);
  const [isValidating, setIsValidating] = useState(false);
  const [clienteInfo, setClienteInfo] = useState(null);
  const [showModalCredito, setShowModalCredito] = useState(false);
  const [showModalSaldoInsuficiente, setShowModalSaldoInsuficiente] = useState(false);
  const [datosCredito, setDatosCredito] = useState(null);
  const [datosSaldoInsuficiente, setDatosSaldoInsuficiente] = useState(null);
  const inputRef = useRef(null);

  // Actualizar UID cuando cambie el prop
  useEffect(() => {
    setUidCliente(uidInicial);
  }, [uidInicial]);

  // Autoenfoque del input cuando se abre el modal
  useEffect(() => {
    if (isOpen && inputRef.current) {
      // Pequeño delay para asegurar que el modal esté completamente renderizado
      const timer = setTimeout(() => {
        inputRef.current.focus();
      }, 100);
      
      return () => clearTimeout(timer);
    }
  }, [isOpen]);

  // Función para manejar cobro con crédito
  const handleCobroCredito = async () => {
    if (!datosCredito) return;
    
    setIsValidating(true);
    try {
      const resultadoCredito = await cobrarConCredito({
        uid: datosCredito.uidCliente,
        monto: datosCredito.montoRequerido,
        idVenta: null
      });
      
      if (resultadoCredito.success) {
        toast.success(`✅ Compra realizada a crédito`, {
          description: `💰 Nueva deuda: $${resultadoCredito.deudaNueva.toLocaleString()}`
        });
        
        setClienteInfo({
          nombre: `${datosCredito.usuario.nombres || ''} ${datosCredito.usuario.apellidos || ''}`.trim() || 'Usuario sin nombre',
          saldo: datosCredito.saldoActual,
          uid: datosCredito.uidCliente,
          tipoPago: 'credito',
          resultadoCredito: resultadoCredito
        });
        
        onConfirm({
          cliente: datosCredito.usuario,
          saldo: datosCredito.saldoActual,
          tipoPago: 'credito',
          resultadoCredito: resultadoCredito,
          yaProcesado: true // Indicar que ya se procesó el cobro
        });
        
        setShowModalCredito(false);
        setDatosCredito(null);
      } else {
        toast.error(`❌ Error en cobro a crédito: ${resultadoCredito.message}`);
      }
    } catch (error) {
      toast.error(`❌ Error: ${error.message}`);
    } finally {
      setIsValidating(false);
    }
  };

  // Función para cancelar cobro con crédito
  const handleCancelarCredito = () => {
    setShowModalCredito(false);
    setDatosCredito(null);
    toast.error("❌ Cobro cancelado");
  };

  // Función para cerrar modal de saldo insuficiente
  const handleCerrarSaldoInsuficiente = () => {
    setShowModalSaldoInsuficiente(false);
    setDatosSaldoInsuficiente(null);
  };

  const handleValidarCliente = async () => {
    if (!uidCliente.trim()) {
      toast.error("❌ Debes ingresar el UID del cliente para continuar");
      return;
    }

    // Validar formato básico del UID
    if (uidCliente.length < 10) {
      toast.error("❌ El UID parece ser muy corto. Verifica que sea correcto");
      return;
    }

    setIsValidating(true);
    try {
      const usuario = await buscarUsuarioPorUid(uidCliente);
      
      if (!usuario) {
        toast.error(`❌ Cliente no encontrado con UID: ${uidCliente.substring(0, 8)}...`);
        return;
      }
      
      if (!usuario.billeteras) {
        toast.error(`❌ El cliente ${usuario.nombres || 'sin nombre'} no tiene billetera registrada`);
        return;
      }

      let saldoActual = parseFloat(usuario.billeteras.saldo) || 0;
      
      // Si el saldo es 0 o no se encontró billetera, intentar consulta directa
      if (saldoActual === 0 || !usuario.billeteras.saldo) {
        try {
          const billeteraDirecta = await buscarBilleteraDirecta(uidCliente);
          if (billeteraDirecta && billeteraDirecta.saldo) {
            saldoActual = parseFloat(billeteraDirecta.saldo) || 0;
          }
        } catch (error) {
          console.warn('⚠️ Error en consulta directa de billetera:', error);
        }
      }
      const montoRequerido = parseFloat(montoTotal) || 0;

      if (isNaN(saldoActual)) {
        toast.error(`❌ Error: El saldo del cliente no es un número válido: ${usuario.billeteras.saldo}`);
        return;
      }

      if (saldoActual < montoRequerido) {
        const faltante = montoRequerido - saldoActual;
        
        // Verificar si tiene crédito aprobado antes de mostrar error
        console.log('🔍 Saldo insuficiente, verificando crédito...');
        const verificacionCredito = await verificarCreditoAprobado(uidCliente);
        
        if (verificacionCredito.success && verificacionCredito.tieneCredito) {
          console.log('✅ Usuario tiene crédito aprobado, procediendo con cobro a crédito');
          
          // Mostrar modal de confirmación de crédito
          setDatosCredito({
            usuario,
            saldoActual,
            montoRequerido,
            faltante,
            uidCliente
          });
          setShowModalCredito(true);
          return;
        } else {
          // No tiene crédito aprobado, mostrar modal de saldo insuficiente
          setDatosSaldoInsuficiente({
            saldoActual,
            montoRequerido,
            faltante
          });
          setShowModalSaldoInsuficiente(true);
          return;
        }
      }

      setClienteInfo({
        nombre: `${usuario.nombres || ''} ${usuario.apellidos || ''}`.trim() || 'Usuario sin nombre',
        email: usuario.email,
        saldo: saldoActual,
        saldoRestante: saldoActual - montoRequerido
      });

      toast.success(`✅ Cliente validado correctamente: ${usuario.nombres || 'Usuario'}`);
      
    } catch (error) {
      console.error('❌ Error al validar cliente:', error);
      toast.error(`❌ Error al validar cliente: ${error.message}
      
      🔍 Detalles del error:
      • UID: ${uidCliente.substring(0, 8)}...
      • Error: ${error.message}
      • Verifica la conexión a internet`);
    } finally {
      setIsValidating(false);
    }
  };

  const handleConfirmarPago = () => {
    if (!clienteInfo) {
      toast.error("❌ Debes validar el cliente primero antes de confirmar el pago");
      return;
    }
    
    if (!uidCliente.trim()) {
      toast.error("❌ No se puede procesar el pago sin UID del cliente");
      return;
    }
    
    toast.success(`✅ Procesando pago de $${montoTotal} para ${clienteInfo.nombre}`);
    onConfirm(uidCliente);
  };

  const handleClose = () => {
    setUidCliente("");
    setClienteInfo(null);
    onClose();
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !isValidating && !isLoading) {
      e.preventDefault();
      e.stopPropagation();
      handleValidarCliente();
    }
  };

  const handleKeyPress = (e) => {
    if (e.key === 'Enter' && !isValidating && !isLoading) {
      e.preventDefault();
      e.stopPropagation();
      handleValidarCliente();
    }
  };

  if (!isOpen) return null;

  const handleModalKeyDown = (e) => {
    if (e.key === 'Enter' && !isValidating && !isLoading) {
      e.preventDefault();
      handleValidarCliente();
    }
  };

  return (
    <Overlay>
      <ModalContainer onKeyDown={handleModalKeyDown} tabIndex={-1}>
        <Header>
          <Title>Validación App Móvil</Title>
          <CloseButton onClick={handleClose}>
            <Icon icon="material-symbols:close" />
          </CloseButton>
        </Header>

        <Content>
          <Section>
            <Label>Monto a cobrar:</Label>
            <Amount>${montoTotal}</Amount>
          </Section>

          <Section>
            <Label>UID del Cliente:</Label>
            <InputText>
              <input
                ref={inputRef}
                value={uidCliente}
                onChange={(e) => setUidCliente(e.target.value)}
                onKeyDown={handleKeyDown}
                onKeyPress={handleKeyPress}
                placeholder="Escanea o ingresa el UID del cliente"
                className="form__field"
                type="text"
                disabled={isValidating || isLoading}
                autoComplete="off"
              />
              <label className="form__label">UID del Cliente</label>
            </InputText>
          </Section>

          {!clienteInfo && (
            <ButtonContainer>
              <Btn1
                titulo={isValidating ? "Validando..." : "Validar Cliente"}
                funcion={handleValidarCliente}
                disabled={isValidating || isLoading}
                bgcolor="#007bff"
                color="#fff"
              />
            </ButtonContainer>
          )}

          {clienteInfo && (
            <ClienteInfo>
              <InfoItem>
                <Icon icon="material-symbols:person" />
                <span><strong>Cliente:</strong> {clienteInfo.nombre}</span>
              </InfoItem>
              <InfoItem>
                <Icon icon="material-symbols:email" />
                <span><strong>Email:</strong> {clienteInfo.email}</span>
              </InfoItem>
              <InfoItem>
                <Icon icon="material-symbols:account-balance-wallet" />
                <span><strong>Saldo actual:</strong> ${clienteInfo.saldo}</span>
              </InfoItem>
              <InfoItem>
                <Icon icon="material-symbols:account-balance-wallet-outline" />
                <span><strong>Saldo restante:</strong> ${clienteInfo.saldoRestante}</span>
              </InfoItem>
            </ClienteInfo>
          )}

          {clienteInfo && (
            <ButtonContainer>
              <Btn1
                titulo={isLoading ? "Procesando..." : "Confirmar Pago"}
                funcion={handleConfirmarPago}
                disabled={isLoading}
                bgcolor="#28a745"
                color="#fff"
              />
              <Btn1
                titulo="Cancelar"
                funcion={handleClose}
                disabled={isLoading}
                bgcolor="#6c757d"
                color="#fff"
              />
            </ButtonContainer>
          )}
        </Content>
      </ModalContainer>
      
      {/* Modal de confirmación de crédito */}
      {showModalCredito && datosCredito && (
        <ModalCredito>
          <ModalContent>
            <Titulo>
              <Icon icon="mdi:credit-card" style={{ fontSize: '28px' }} />
              Crédito Aprobado
            </Titulo>
            
            <Descripcion>
              <InfoRow>
                <InfoLabel>💰 Saldo disponible:</InfoLabel>
                <InfoValor>${datosCredito.saldoActual.toLocaleString()}</InfoValor>
              </InfoRow>
              <InfoRow>
                <InfoLabel>💸 Monto requerido:</InfoLabel>
                <InfoValor>${datosCredito.montoRequerido.toLocaleString()}</InfoValor>
              </InfoRow>
              <InfoRow>
                <InfoLabel>📉 Faltante:</InfoLabel>
                <InfoValor>${datosCredito.faltante.toLocaleString()}</InfoValor>
              </InfoRow>
            </Descripcion>
            
            <p style={{ fontSize: '16px', color: '#6B7280', margin: '16px 0' }}>
              ¿Desea proceder con el cobro a crédito?<br/>
              Se sumará <strong>${datosCredito.montoRequerido.toLocaleString()}</strong> a la deuda del cliente.
            </p>
            
            <BotonesContainer>
              <BotonCredito onClick={handleCobroCredito} disabled={isValidating}>
                {isValidating ? 'Procesando...' : 'Proceder con Crédito'}
              </BotonCredito>
              <BotonCancelar onClick={handleCancelarCredito} disabled={isValidating}>
                Cancelar
              </BotonCancelar>
            </BotonesContainer>
          </ModalContent>
        </ModalCredito>
      )}
      
      {/* Modal de saldo insuficiente */}
      {showModalSaldoInsuficiente && datosSaldoInsuficiente && (
        <ModalSaldoInsuficiente>
          <ModalContentError>
            <TituloError>
              <Icon icon="mdi:alert-circle" style={{ fontSize: '28px' }} />
              Saldo Insuficiente
            </TituloError>
            
            <DescripcionError>
              <InfoRow>
                <InfoLabel>💰 Saldo disponible:</InfoLabel>
                <InfoValor>${datosSaldoInsuficiente.saldoActual.toLocaleString()}</InfoValor>
              </InfoRow>
              <InfoRow>
                <InfoLabel>💸 Monto requerido:</InfoLabel>
                <InfoValor>${datosSaldoInsuficiente.montoRequerido.toLocaleString()}</InfoValor>
              </InfoRow>
              <InfoRow>
                <InfoLabel>📉 Faltante:</InfoLabel>
                <InfoValor>${datosSaldoInsuficiente.faltante.toLocaleString()}</InfoValor>
              </InfoRow>
            </DescripcionError>
            
            <p style={{ fontSize: '16px', color: '#6B7280', margin: '16px 0' }}>
              El cliente no tiene saldo suficiente para realizar esta compra<br/>
              y no cuenta con crédito aprobado.
            </p>
            
            <BotonCerrar onClick={handleCerrarSaldoInsuficiente}>
              Entendido
            </BotonCerrar>
          </ModalContentError>
        </ModalSaldoInsuficiente>
      )}
    </Overlay>
  );
};

const Overlay = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.7);
  backdrop-filter: blur(4px);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
`;

const ModalContainer = styled.div`
  background: #ffffff;
  border-radius: 16px;
  padding: 32px;
  max-width: 600px;
  width: 95%;
  max-height: 85vh;
  overflow-y: auto;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
  border: 1px solid #e0e0e0;
  position: relative;
  
  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 4px;
    background: linear-gradient(90deg, #007bff, #28a745);
    border-radius: 16px 16px 0 0;
  }
`;

const Header = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
  padding-bottom: 16px;
  border-bottom: 2px solid #f0f0f0;
`;

const Title = styled.h2`
  margin: 0;
  color: #2c3e50;
  font-size: 24px;
  font-weight: 700;
  display: flex;
  align-items: center;
  gap: 8px;
  
  &::before {
    content: '📱';
    font-size: 20px;
  }
`;

const CloseButton = styled.button`
  background: #f8f9fa;
  border: 1px solid #e9ecef;
  cursor: pointer;
  padding: 10px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #6c757d;
  transition: all 0.2s ease;
  
  &:hover {
    background: #e9ecef;
    color: #495057;
    transform: scale(1.05);
  }
  
  .icono {
    font-size: 18px;
  }
`;

const Content = styled.div`
  display: flex;
  flex-direction: column;
  gap: 20px;
`;

const Section = styled.div`
  display: flex;
  flex-direction: column;
  gap: 12px;
`;

const Label = styled.label`
  font-weight: 600;
  color: #495057;
  font-size: 15px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
`;

const Amount = styled.div`
  font-size: 28px;
  font-weight: 700;
  color: #28a745;
  text-align: center;
  padding: 20px;
  background: linear-gradient(135deg, #d4edda 0%, #c3e6cb 100%);
  border-radius: 12px;
  border: 2px solid #28a745;
  box-shadow: 0 4px 12px rgba(40, 167, 69, 0.2);
  position: relative;
  
  &::before {
    content: '💰';
    position: absolute;
    top: -8px;
    left: 20px;
    background: #ffffff;
    padding: 4px 8px;
    border-radius: 50%;
    font-size: 16px;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  }
`;

const ButtonContainer = styled.div`
  display: flex;
  gap: 12px;
  justify-content: center;
  margin-top: 16px;
`;

const ClienteInfo = styled.div`
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-radius: 12px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 16px;
  border: 1px solid #dee2e6;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
`;

const InfoItem = styled.div`
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 15px;
  color: #2c3e50;
  padding: 8px 0;
  
  .icono {
    font-size: 20px;
    color: #007bff;
    background: #ffffff;
    padding: 6px;
    border-radius: 50%;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  }
  
  strong {
    color: #495057;
    font-weight: 600;
  }
`;
