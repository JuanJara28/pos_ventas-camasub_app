import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { obtenerCorreosPermitidos } from "../../utils/emailValidation";

const InfoContainer = styled.div`
  background: linear-gradient(135deg, #e3f2fd 0%, #f3e5f5 100%);
  border: 1px solid #2196f3;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 20px;
  box-shadow: 0 2px 8px rgba(33, 150, 243, 0.1);
`;

const InfoHeader = styled.div`
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 12px;
`;

const InfoTitle = styled.h4`
  margin: 0;
  color: #1976d2;
  font-size: 0.9rem;
  font-weight: 600;
`;

const InfoText = styled.p`
  margin: 0;
  color: #424242;
  font-size: 0.85rem;
  line-height: 1.4;
`;

const CorreosList = styled.div`
  margin-top: 8px;
`;

const CorreoItem = styled.div`
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 4px;
  font-size: 0.8rem;
  color: #666;
`;

export function InfoCorreosPermitidos() {
  const correosPermitidos = obtenerCorreosPermitidos();

  return (
    <InfoContainer>
      <InfoHeader>
        <Icon icon="material-symbols:info" style={{ color: '#1976d2', fontSize: '1.2rem' }} />
        <InfoTitle>Acceso Administrativo Restringido</InfoTitle>
      </InfoHeader>
      
      <InfoText>
        Solo los siguientes correos electrónicos están autorizados para el acceso administrativo con Google:
      </InfoText>
      
      <CorreosList>
        {correosPermitidos.map((correo, index) => (
          <CorreoItem key={index}>
            <Icon icon="material-symbols:email" style={{ fontSize: '0.9rem' }} />
            <span>{correo}</span>
          </CorreoItem>
        ))}
      </CorreosList>
    </InfoContainer>
  );
}
