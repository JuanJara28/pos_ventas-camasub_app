import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";

export const PrintStatus = ({ isPrinting, environment, printerName }) => {
  const isDevelopment = environment === 'development';
  
  return (
    <Container>
      <StatusItem>
        <Icon 
          icon={isPrinting ? "eos-icons:loading" : "material-symbols:print"} 
          className={isPrinting ? "spinning" : ""} 
        />
        <span>{isPrinting ? "Imprimiendo..." : "Listo para imprimir"}</span>
      </StatusItem>
      
      <StatusItem>
        <Icon icon={isDevelopment ? "material-symbols:computer" : "material-symbols:cloud"} />
        <span>{isDevelopment ? "Desarrollo" : "Producción"}</span>
      </StatusItem>
      
      {printerName && printerName !== "-" && (
        <StatusItem>
          <Icon icon="material-symbols:print" />
          <span>{printerName}</span>
        </StatusItem>
      )}
    </Container>
  );
};

const Container = styled.div`
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 12px;
  background: ${({ theme }) => theme.bgsecondary};
  border-radius: 8px;
  border: 1px solid ${({ theme }) => theme.border};
`;

const StatusItem = styled.div`
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: ${({ theme }) => theme.textsecondary};
  
  .icono {
    font-size: 16px;
  }
  
  .spinning {
    animation: spin 1s linear infinite;
  }
  
  @keyframes spin {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
  }
`;

