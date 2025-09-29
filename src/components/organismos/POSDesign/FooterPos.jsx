import styled from "styled-components";
import { useState, useEffect, useRef } from "react";
import { Device } from "../../../styles/breakpoints";
import { Btn1 } from "../../moleculas/Btn1";
import { Icon } from "@iconify/react/dist/iconify.js";

import { useCierreCajaStore } from "../../../store/CierreCajaStore";
import { useUsuariosStore } from "../../../store/UsuariosStore";
import { useVentasStore } from "../../../store/VentasStore";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { InputText } from "../../organismos/formularios/InputText";
import { buscarUsuarioPorUid, recargarBilletera } from "../../../supabase/crudBilleteraAppMovil";
import { InsertarMovCaja } from "../../../supabase/crudMovimientosCaja.jsx";
import { useMetodosPagoStore } from "../../../store/MetodosPagoStore.jsx";
import { useEmpresaStore } from "../../../store/EmpresaStore.jsx";
export function FooterPos() {
  const [isOpenRecarga, setIsOpenRecarga] = useState(false);
  const [uidRecarga, setUidRecarga] = useState("");
  const inputUidRef = useRef(null);
  const [usuarioEncontrado, setUsuarioEncontrado] = useState(null);
  const [isOpenMonto, setIsOpenMonto] = useState(false);
  const [montoRecarga, setMontoRecarga] = useState("");
  const [metodoRecarga, setMetodoRecarga] = useState("");
  const { eliminarVenta,idventa } = useVentasStore();
  const { setStateIngresoSalida, setTipoRegistro, setStateCierraCaja, dataCierreCaja } =
  useCierreCajaStore();
  const { datausuarios } = useUsuariosStore();
  const queryClient = useQueryClient()
  const { dataempresa } = useEmpresaStore();
  const { dataMetodosPago, mostrarMetodosPago } = useMetodosPagoStore();
  const {mutate:mutateEliminarVenta,isPending} = useMutation({
    mutationKey:["eliminar venta"],
    mutationFn: ()=>{
      if(idventa>0){
       return eliminarVenta({id:idventa})
      }else{
        return Promise.reject(new Error("Sin registro de venta para eliminar"))
      }
    },
    onError:(error)=>{
      toast.error(`Error: ${error.message}`)
    },
    onSuccess:()=>{
      toast.success("Venta eliminada")
      queryClient.invalidateQueries(["mostrar detalle venta"])
    }
  })
  
  useEffect(()=>{
    if(isOpenRecarga && inputUidRef.current){
      const t = setTimeout(()=> inputUidRef.current && inputUidRef.current.focus(), 50);
      return ()=> clearTimeout(t);
    }
  },[isOpenRecarga]);
  useEffect(()=>{
    if(!dataMetodosPago && dataempresa?.id){
      mostrarMetodosPago({ id_empresa: dataempresa.id }).catch(()=>{});
    }
  },[dataMetodosPago, dataempresa, mostrarMetodosPago]);
  return (
    <Footer>
      <article className="content">
        <Btn1 disabled={isPending}
          bgcolor="#f44141"
          color="#fff"
          funcion={mutateEliminarVenta}
          icono={<Icon icon="mdi:trash-can-outline" />}
          titulo="Eliminar venta"
        />
        <Btn1
          bgcolor="#fff"
          color="#2d2d2d"
          funcion={()=>setStateCierraCaja(true)}
          icono={<Icon icon="mdi:lock-outline" />}
          titulo="Cerrar caja"
        />
        <Btn1
          bgcolor="#fff"
          color="#2d2d2d"
          funcion={()=>{
            setStateIngresoSalida(true)
        setTipoRegistro("ingreso")
          } }
          icono={<Icon icon="mdi:cash-plus" />}
          titulo="Ingresar dinero"
        />
        <Btn1
           bgcolor="#fff"
          color="#2d2d2d"
          funcion={()=>{
            setStateIngresoSalida(true)
        setTipoRegistro("salida")
          } }
          icono={<Icon icon="mdi:cash-minus" />}
          titulo="Retirar dinero"
        />
        <Btn1
          bgcolor="#e6f0ff"
          color="#1a56db"
          funcion={() => setIsOpenRecarga(true)}
          icono={<Icon icon="mdi:cellphone-charging" />}
          titulo="Recargar App móvil"
        />
        {isOpenRecarga && (
          <Overlay>
            <Modal>
              <header className="modal__header">
                <h3>
                  <Icon icon="mdi:cellphone-charging" /> Recargar App móvil
                </h3>
                <button className="close" onClick={() => setIsOpenRecarga(false)}>
                  <Icon icon="mdi:close" />
                </button>
              </header>
              <div className="modal__body">
                <InputText>
                  <input
                    ref={inputUidRef}
                    value={uidRecarga}
                    onChange={(e)=>setUidRecarga(e.target.value)}
                    onKeyDown={async (e)=>{
                      if(e.key === 'Enter'){
                        if(!uidRecarga.trim()){
                          toast.error("Ingresa el UID del usuario");
                          return;
                        }
                        try{
                          const usuario = await buscarUsuarioPorUid(uidRecarga.trim());
                          if(!usuario){
                            toast.error("Usuario no encontrado");
                            return;
                          }
                          setUsuarioEncontrado(usuario);
                          setIsOpenRecarga(false);
                          setIsOpenMonto(true);
                        }catch(err){
                          toast.error(`Error buscando usuario: ${err.message}`);
                        }
                      }
                    }}
                    placeholder="UID del usuario"
                    className="form__field"
                    type="text"
                  />
                  <label className="form__label">UID del usuario</label>
                </InputText>
              </div>
              <footer className="modal__footer">
                <Btn1
                  bgcolor="#1a56db"
                  color="#fff"
                  titulo="Confirmar"
                  funcion={()=>{
                    if(!uidRecarga.trim()){
                      toast.error("Ingresa el UID del usuario");
                      return;
                    }
                    toast.success(`UID capturado: ${uidRecarga}`);
                    setIsOpenRecarga(false);
                    setUidRecarga("");
                  }}
                />
                <Btn1
                  bgcolor="#6b7280"
                  color="#fff"
                  titulo="Cancelar"
                  funcion={()=>{
                    setIsOpenRecarga(false);
                    setUidRecarga("");
                  }}
                />
              </footer>
            </Modal>
          </Overlay>
        )}
        {isOpenMonto && usuarioEncontrado && (
          <Overlay>
            <Modal>
              <header className="modal__header">
                <h3>
                  <Icon icon="mdi:wallet-plus" /> Monto de recarga
                </h3>
                <button className="close" onClick={() => setIsOpenMonto(false)}>
                  <Icon icon="mdi:close" />
                </button>
              </header>
              <div className="modal__body">
                <p><strong>Cliente:</strong> {usuarioEncontrado.nombres || ''} {usuarioEncontrado.apellidos || ''}</p>
                <InputText>
                  <input
                    value={montoRecarga}
                    onChange={(e)=> setMontoRecarga(e.target.value)}
                    placeholder="Monto a recargar"
                    className="form__field"
                    type="number"
                    min="0"
                    step="0.01"
                  />
                  <label className="form__label">Monto</label>
                </InputText>
                <div style={{display:'flex', gap:8, marginTop:8}}>
                  <Btn1 titulo="Efectivo" bgcolor={metodoRecarga==='efectivo'? '#16a34a':'#fff'} color={metodoRecarga==='efectivo'? '#fff':'#111827'} funcion={()=> setMetodoRecarga('efectivo')} />
                  <Btn1 titulo="Transferencia" bgcolor={metodoRecarga==='transferencia'? '#0284c7':'#fff'} color={metodoRecarga==='transferencia'? '#fff':'#111827'} funcion={()=> setMetodoRecarga('transferencia')} />
                </div>
              </div>
              <footer className="modal__footer">
                <Btn1
                  bgcolor="#1a56db"
                  color="#fff"
                  titulo="Recargar"
                  funcion={async ()=>{
                    const monto = parseFloat(montoRecarga);
                    if(isNaN(monto) || monto<=0){
                      toast.error('Ingresa un monto válido');
                      return;
                    }
                    if(!metodoRecarga){
                      toast.error('Selecciona el método de pago');
                      return;
                    }
                    try{
                      await recargarBilletera({ uid: usuarioEncontrado.id_auth_supabase, monto, metodo: metodoRecarga });

                      // Registrar en movimientos de caja según método
                      let idMetodoPago = null;
                      if (metodoRecarga === 'efectivo') {
                        const metodo = dataMetodosPago?.find((m)=> m.nombre === 'Efectivo');
                        idMetodoPago = metodo?.id || null;
                      } else if (metodoRecarga === 'transferencia') {
                        const metodo = dataMetodosPago?.find((m)=> m.nombre === 'Transferencia');
                        idMetodoPago = metodo?.id || null;
                      }
                      const pmov = {
                        tipo_movimiento: 'ingreso',
                        monto,
                        descripcion: metodoRecarga === 'efectivo' ? 'Recarga billetera App móvil' : 'Recarga billetera App móvil (transferencia)',
                        id_metodo_pago: idMetodoPago,
                        id_usuario: datausuarios?.id || null,
                        id_cierre_caja: dataCierreCaja?.id || null,
                        id_ventas: null,
                        vuelto: 0,
                      };
                      await InsertarMovCaja(pmov);
                      // refrescar paneles de caja
                      try{
                        await queryClient.invalidateQueries(["mostrar efectivo sin ventas movCaja"]);
                        await queryClient.invalidateQueries(["mostrar ventas metodoPago movCaja"]);
                      }catch{ /* noop */ }

                      toast.success('Recarga realizada correctamente');
                      setIsOpenMonto(false);
                      setMontoRecarga('');
                      setMetodoRecarga('');
                      setUsuarioEncontrado(null);
                    }catch(err){
                      toast.error(`Error al recargar: ${err.message}`);
                    }
                  }}
                />
                <Btn1 bgcolor="#6b7280" color="#fff" titulo="Cancelar" funcion={()=>{ setIsOpenMonto(false); setMontoRecarga(''); setMetodoRecarga(''); }} />
              </footer>
            </Modal>
          </Overlay>
        )}
        {/* <Btn1
          bgcolor="#fff"
          color="#2d2d2d"
          icono={<Icon icon="icon-park:preview-open" />}
          titulo="Ver ventas del día"
        /> */}
      </article>
    </Footer>
  );
}
const Footer = styled.section`
  grid-area: footer;
  /* background-color: rgba(57, 231, 26, 0.5); */
  display: none;

  @media ${Device.desktop} {
    display: flex;
  }
  .content {
    display: flex;
    align-items: center;
    gap: 8px;
  }
`;

const Overlay = styled.div`
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.45);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
`;

const Modal = styled.div`
  background: #ffffff;
  border-radius: 16px;
  width: 520px;
  max-width: 95vw;
  padding: 20px;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.25);
  border: 1px solid #e5e7eb;

  .modal__header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    margin-bottom: 12px;
  }
  .modal__header h3 {
    margin: 0;
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 18px;
  }
  .close {
    background: transparent;
    border: none;
    cursor: pointer;
    color: #374151;
  }
  .modal__body {
    margin: 10px 0 16px 0;
  }
  .modal__footer {
    display: flex;
    gap: 8px;
    justify-content: flex-end;
  }
`;
