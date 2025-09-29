import styled from "styled-components";
import { useState } from "react";
import { Btn1 } from "../moleculas/Btn1";
import { useEmpresaStore } from "../../store/EmpresaStore";
import { AgregarAppMovilAExistente, VerificarYCrearMetodosPago } from "../../utils/metodosPagoUtils";
import { toast } from "sonner";
import { useQueryClient } from "@tanstack/react-query";

export const AdminMetodosPago = () => {
  const { dataempresa } = useEmpresaStore();
  const [isLoading, setIsLoading] = useState(false);
  const queryClient = useQueryClient();

  const handleAgregarAppMovil = async () => {
    if (!dataempresa?.id) {
      toast.error("No se encontró información de la empresa");
      return;
    }

    setIsLoading(true);
    try {
      const result = await AgregarAppMovilAExistente(dataempresa.id);
      
      if (result.success) {
        toast.success(result.message);
        // Refrescar la lista de métodos de pago
        queryClient.invalidateQueries(["mostrar metodos de pago"]);
      } else {
        toast.error(`Error: ${result.error}`);
      }
    } catch (error) {
      toast.error(`Error: ${error.message}`);
    } finally {
      setIsLoading(false);
    }
  };

  const handleVerificarTodos = async () => {
    if (!dataempresa?.id) {
      toast.error("No se encontró información de la empresa");
      return;
    }

    setIsLoading(true);
    try {
      const result = await VerificarYCrearMetodosPago(dataempresa.id);
      
      if (result.success) {
        if (result.creados) {
          toast.success(`Métodos creados: ${result.creados.map(m => m.nombre).join(", ")}`);
        } else {
          toast.success(result.message);
        }
        // Refrescar la lista de métodos de pago
        queryClient.invalidateQueries(["mostrar metodos de pago"]);
      } else {
        toast.error(`Error: ${result.error}`);
      }
    } catch (error) {
      toast.error(`Error: ${error.message}`);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <Container>
      <Title>Administración de Métodos de Pago</Title>
      <Info>
        <p><strong>Empresa:</strong> {dataempresa?.nombre || "No encontrada"}</p>
        <p><strong>ID Empresa:</strong> {dataempresa?.id || "No encontrado"}</p>
      </Info>
      
      <ButtonContainer>
        <Btn1
          titulo={isLoading ? "Procesando..." : "Agregar App móvil"}
          funcion={handleAgregarAppMovil}
          disabled={isLoading}
          bgcolor="#007bff"
          color="#fff"
        />
        
        <Btn1
          titulo={isLoading ? "Procesando..." : "Verificar/Crear Todos"}
          funcion={handleVerificarTodos}
          disabled={isLoading}
          bgcolor="#28a745"
          color="#fff"
        />
      </ButtonContainer>

      <Instructions>
        <h3>Instrucciones:</h3>
        <ul>
          <li><strong>Agregar App móvil:</strong> Solo crea el método "App móvil" si no existe</li>
          <li><strong>Verificar/Crear Todos:</strong> Crea todos los métodos de pago por defecto (Efectivo, Tarjeta, Transferencia, App móvil)</li>
          <li>Después de ejecutar, refresca la página de métodos de pago para ver los cambios</li>
        </ul>
      </Instructions>
    </Container>
  );
};

const Container = styled.div`
  padding: 20px;
  max-width: 600px;
  margin: 0 auto;
`;

const Title = styled.h1`
  color: #333;
  text-align: center;
  margin-bottom: 20px;
`;

const Info = styled.div`
  background: #f8f9fa;
  padding: 15px;
  border-radius: 8px;
  margin-bottom: 20px;
  
  p {
    margin: 5px 0;
    color: #666;
  }
`;

const ButtonContainer = styled.div`
  display: flex;
  gap: 15px;
  justify-content: center;
  margin-bottom: 30px;
`;

const Instructions = styled.div`
  background: #e9ecef;
  padding: 15px;
  border-radius: 8px;
  
  h3 {
    margin-top: 0;
    color: #495057;
  }
  
  ul {
    margin: 10px 0;
    padding-left: 20px;
  }
  
  li {
    margin: 8px 0;
    color: #6c757d;
  }
`;
