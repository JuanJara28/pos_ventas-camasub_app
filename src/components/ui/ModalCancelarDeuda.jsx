import { useState } from "react";
import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { toast } from "sonner";

const ModalOverlay = styled.div`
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
`;

const ModalContainer = styled.div`
  background: ${({ theme }) => theme.bgcards};
  border-radius: 20px;
  padding: 32px;
  width: 90%;
  max-width: 520px;
  box-shadow: 0 25px 50px rgba(0, 0, 0, 0.2);
  border: 1px solid ${({ theme }) => theme.border};
  position: relative;
  overflow: hidden;

  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 4px;
    background: linear-gradient(90deg, #dc3545, #c82333);
  }
`;

const ModalHeader = styled.div`
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
  padding-bottom: 16px;
  border-bottom: 1px solid ${({ theme }) => theme.border};
`;

const ModalTitle = styled.h2`
  font-size: 1.6rem;
  font-weight: 700;
  color: ${({ theme }) => theme.text};
  margin: 0;
  display: flex;
  align-items: center;
  gap: 12px;

  svg {
    color: #dc3545;
    font-size: 1.8rem;
  }
`;

const CloseButton = styled.button`
  background: none;
  border: none;
  color: ${({ theme }) => theme.text};
  font-size: 1.5rem;
  cursor: pointer;
  padding: 8px;
  border-radius: 8px;
  transition: all 0.2s ease;

  &:hover {
    background: ${({ theme }) => theme.bg};
  }
`;

const ModalContent = styled.div`
  margin-bottom: 24px;
`;

const InfoCard = styled.div`
  background: linear-gradient(135deg, ${({ theme }) => theme.bg} 0%, ${({ theme }) => theme.bgcards} 100%);
  border: 1px solid ${({ theme }) => theme.border};
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 24px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
`;

const InfoRow = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;

  &:last-child {
    margin-bottom: 0;
  }
`;

const InfoLabel = styled.span`
  font-size: 0.9rem;
  color: ${({ theme }) => theme.textSecondary};
`;

const InfoValue = styled.span`
  font-size: 1rem;
  font-weight: 600;
  color: ${({ theme }) => theme.text};
`;

const DeudaValue = styled(InfoValue)`
  color: #dc3545;
  font-size: 1.3rem;
  font-weight: 700;
  text-shadow: 0 1px 2px rgba(220, 53, 69, 0.2);
`;

const FormGroup = styled.div`
  margin-bottom: 20px;
`;

const Label = styled.label`
  display: block;
  font-size: 0.9rem;
  font-weight: 500;
  color: ${({ theme }) => theme.text};
  margin-bottom: 8px;
`;

const InputContainer = styled.div`
  position: relative;
  display: flex;
  align-items: center;
  background: ${({ theme }) => theme.bg};
  border: 2px solid ${({ theme }) => theme.border};
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.3s ease;

  &:focus-within {
    border-color: #dc3545;
    box-shadow: 0 0 0 3px rgba(220, 53, 69, 0.1);
  }
`;

const CurrencySymbol = styled.div`
  background: linear-gradient(135deg, #dc3545, #c82333);
  color: white;
  padding: 16px 16px;
  font-weight: 700;
  font-size: 1rem;
  display: flex;
  align-items: center;
  justify-content: center;
  min-width: 50px;
  max-width: 50px;
`;

const Input = styled.input`
  flex: 1;
  padding: 16px 20px;
  border: none;
  background: transparent;
  font-size: 1.2rem;
  font-weight: 600;
  color: ${({ theme }) => theme.text};
  outline: none;
  text-align: right;
  min-width: 0;

  &::placeholder {
    color: ${({ theme }) => theme.textSecondary};
    font-weight: 400;
  }

  &:disabled {
    color: ${({ theme }) => theme.textSecondary};
    cursor: not-allowed;
  }

  /* Asegurar que el texto no se desborde */
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
`;

const ModalActions = styled.div`
  display: flex;
  gap: 12px;
  justify-content: flex-end;
`;

const Button = styled.button`
  padding: 14px 28px;
  border-radius: 12px;
  font-size: 0.95rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  border: none;
  display: flex;
  align-items: center;
  gap: 8px;
  position: relative;
  overflow: hidden;

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
    transform: none !important;
  }

  &:not(:disabled):hover {
    transform: translateY(-2px);
  }

  &:not(:disabled):active {
    transform: translateY(0);
  }
`;

const CancelButton = styled(Button)`
  background: ${({ theme }) => theme.bg};
  color: ${({ theme }) => theme.text};
  border: 2px solid ${({ theme }) => theme.border};

  &:hover:not(:disabled) {
    background: ${({ theme }) => theme.bgcards};
    box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
  }
`;

const ConfirmButton = styled(Button)`
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(40, 167, 69, 0.3);

  &:hover:not(:disabled) {
    background: linear-gradient(135deg, #218838 0%, #1ea085 100%);
    box-shadow: 0 8px 20px rgba(40, 167, 69, 0.4);
  }
`;

const ErrorMessage = styled.div`
  background: #f8d7da;
  color: #721c24;
  padding: 12px;
  border-radius: 8px;
  font-size: 0.9rem;
  margin-bottom: 16px;
  border: 1px solid #f5c6cb;
`;

const SuccessMessage = styled.div`
  background: #d4edda;
  color: #155724;
  padding: 12px;
  border-radius: 8px;
  font-size: 0.9rem;
  margin-bottom: 16px;
  border: 1px solid #c3e6cb;
`;

export function ModalCancelarDeuda({ 
  isOpen, 
  onClose, 
  deudaActual, 
  onCancelarDeuda,
  isLoading = false 
}) {
  const [montoAbono, setMontoAbono] = useState("");
  const [error, setError] = useState("");

  const handleMontoChange = (e) => {
    const value = e.target.value;
    
    // Solo permitir números y un punto decimal
    if (value === "" || /^\d*\.?\d*$/.test(value)) {
      const numericValue = parseFloat(value) || 0;
      
      // Validar que no exceda la deuda actual
      if (numericValue > deudaActual) {
        setError(`El monto no puede ser mayor a la deuda actual ($${deudaActual.toLocaleString()})`);
      } else if (numericValue <= 0) {
        setError("El monto debe ser mayor a cero");
      } else {
        setError("");
      }
      
      setMontoAbono(value);
    }
  };

  const handleConfirm = () => {
    const monto = parseFloat(montoAbono);
    
    if (!monto || monto <= 0) {
      setError("Por favor ingresa un monto válido");
      return;
    }
    
    if (monto > deudaActual) {
      setError(`El monto no puede ser mayor a la deuda actual`);
      return;
    }

    onCancelarDeuda(monto);
  };

  const handleClose = () => {
    setMontoAbono("");
    setError("");
    onClose();
  };

  const isFormValid = montoAbono && parseFloat(montoAbono) > 0 && parseFloat(montoAbono) <= deudaActual && !error;

  if (!isOpen) return null;

  return (
    <ModalOverlay onClick={handleClose}>
      <ModalContainer onClick={(e) => e.stopPropagation()}>
        <ModalHeader>
          <ModalTitle>
            <Icon icon="material-symbols:account-balance-wallet" />
            Cancelar Deuda
          </ModalTitle>
          <CloseButton onClick={handleClose}>
            <Icon icon="material-symbols:close" />
          </CloseButton>
        </ModalHeader>

        <ModalContent>
          <InfoCard>
            <InfoRow>
              <InfoLabel>Deuda Actual:</InfoLabel>
              <DeudaValue>${deudaActual.toLocaleString()}</DeudaValue>
            </InfoRow>
            <InfoRow>
              <InfoLabel>Monto Máximo:</InfoLabel>
              <InfoValue>${deudaActual.toLocaleString()}</InfoValue>
            </InfoRow>
          </InfoCard>

          {error && <ErrorMessage>{error}</ErrorMessage>}

          <FormGroup>
            <Label>Monto a Abonar</Label>
            <InputContainer>
              <CurrencySymbol>$</CurrencySymbol>
              <Input
                type="text"
                value={montoAbono}
                onChange={handleMontoChange}
                placeholder="0"
                disabled={isLoading}
                maxLength={12}
              />
            </InputContainer>
          </FormGroup>
        </ModalContent>

        <ModalActions>
          <CancelButton onClick={handleClose} disabled={isLoading}>
            <Icon icon="material-symbols:cancel" />
            Cancelar
          </CancelButton>
          <ConfirmButton 
            onClick={handleConfirm} 
            disabled={!isFormValid || isLoading}
          >
            {isLoading ? (
              <>
                <Icon icon="eos-icons:loading" className="animate-spin" />
                Procesando...
              </>
            ) : (
              <>
                <Icon icon="material-symbols:check" />
                Confirmar Abono
              </>
            )}
          </ConfirmButton>
        </ModalActions>
      </ModalContainer>
    </ModalOverlay>
  );
}
