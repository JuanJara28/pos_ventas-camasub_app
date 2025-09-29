import styled from "styled-components";
import { Btn1 } from "../../moleculas/Btn1";
import { Device } from "../../../styles/breakpoints";
import { Icon } from "@iconify/react";
import { useDetalleVentasStore, useEmpresaStore, useVentasStore } from "../../..";
import {FormatearNumeroDinero} from "../../../utils/Conversiones"
import {useValidarPermisosOperativos} from "../../../hooks/useValidarPermisosOperativos"
export function TotalPos() {
  const {setStateMetodosPago} = useVentasStore()
  const {total} = useDetalleVentasStore()
  const {dataempresa} = useEmpresaStore()
  const {validarPermiso} = useValidarPermisosOperativos()
  // const textLength = total.length;
  // // Definir las clases CSS para diferentes longitudes de texto
  // let textSizeClass = 'medium-text';
  // if (textLength < 10) {
  //   textSizeClass = 'large-text';
  // } else if (textLength < 20) {
  //   textSizeClass = 'medium-text';
  // } else {
  //   textSizeClass = 'small-text';
  // }
  const validarPermisoCobrar = ()=>{
    const hasPermission = validarPermiso("Cobrar venta")
    if(!hasPermission) return;
    setStateMetodosPago()
  }
  return (
    <Container>
    <section className="imagen">
        <Icon icon="mdi:cash-multiple" color="#003087" width={48} height={48} />
      </section>
      <section className="contentTotal">
        <section className="contentTituloTotal">
          <Btn1 border="2px"  bgcolor="#ffffff"   color="#003087" funcion={validarPermisoCobrar} titulo="COBRAR" icono={<Icon icon="mdi:cash-register" />} />
         
        </section>
        <span>{FormatearNumeroDinero(total,dataempresa?.currency,dataempresa?.iso)}</span>
      
      </section> 
    </Container>
  );
}
const Container = styled.div`
  display: flex;
  text-align: center;
  justify-content: space-between;
  border-radius: 15px;
  font-weight: 700;
  font-size: 38px;
  background-color: #e6f0ff;
  padding: 10px;
  color: #003087;
  position: relative;
  overflow: hidden;
  &::after {
    content: "";
    display: block;
    width: 100px;
    height: 100px;
    background-color: #cfe0ff;
    position: absolute;
    border-radius: 50%;
    top: -20px;
    left: -15px;
  }
  &::before {
    content: "";
    display: block;
    width: 20px;
    height: 20px;
    background-color: ${({ theme }) => theme.bgtotal};
    position: absolute;
    border-radius: 50%;
    top: 5px;
    right: 5px;
  }
  .imagen {
    z-index: 1;
    width: 55px;
   
    position: relative;
    @media ${Device.desktop} {
      bottom: initial;
    }
    img {
      width: 100%;
    }
  }
  .contentTotal {
    z-index:10;
    margin-top: 10px;
    display: flex;
    flex-direction: column;
    .contentTituloTotal {
      display: flex;
      align-items: center;
      position: relative;
      margin-top: 30px;
      justify-content:end;
      align-content:end;
      @media ${Device.desktop} {
        display: none;
      }
    }
  }
`;
