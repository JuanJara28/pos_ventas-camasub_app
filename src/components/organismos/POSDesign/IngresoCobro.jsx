import styled from "styled-components";
import { Icon } from "@iconify/react/dist/iconify.js";
import { InputText } from "../formularios/InputText";
import { FormatearNumeroDinero } from "../../../utils/Conversiones";
import { useEffect, useState, forwardRef, useImperativeHandle } from "react";
import { Btn1 } from "../../moleculas/Btn1";
import { cobrarConBilletera } from '../../../supabase/crudBilleteraAppMovil';
import { cobrarConCredito } from '../../../supabase/crudCreditoPOS';
import { diagnosticarBilleteras, crearPoliticasRLSBilleteras, deshabilitarRLSBilleteras } from '../../../supabase/diagnosticoBilleteras';
import { solucionarRLSBilleteras, verificarEstadoRLS } from '../../../supabase/fixBilleterasRLS';
import { useUsuariosStore } from "../../../store/UsuariosStore";
import { useSucursalesStore } from "../../../store/SucursalesStore";
import { useEmpresaStore } from "../../../store/EmpresaStore";
import { useVentasStore } from "../../../store/VentasStore";
import { useDetalleVentasStore } from "../../../store/DetalleVentasStore";
import { toast } from "sonner";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { PanelBuscador } from "./PanelBuscador";
import { useClientesProveedoresStore } from "../../../store/ClientesProveedoresStore";
import { useMetodosPagoStore } from "../../../store/MetodosPagoStore";
import { useCierreCajaStore } from "../../../store/CierreCajaStore";
import { useMovCajaStore } from "../../../store/MovCajaStore";
import { useFormattedDate } from "../../../hooks/useFormattedDate";
import { useAsignacionCajaSucursalStore } from "../../../store/AsignacionCajaSucursalStore";
import { useSerializacionStore } from "../../../store/SerializacionStore";
import { useImpresorasStore } from "../../../store/ImpresorasStore";
import ticket from "../../../reports/TicketVenta";
import { RegistrarClientesProveedores } from "../formularios/RegistrarClientesProveedores";
import { useGlobalStore } from "../../../store/GlobalStore";
import { usePrintTicket } from "../../../hooks/usePrintTicket";
import { ModalValidacionAppMovil } from "../../ui/ModalValidacionAppMovil";

export const IngresoCobro = forwardRef((props, ref) => {
  // Estados locales
  const [uidAppMovil, setUidAppMovil] = useState("");
  const [valoresPago, setValoresPago] = useState({});
  const [vuelto, setVuelto] = useState(0);
  const [restante, setRestante] = useState(0);
  const [precioVenta, setPrecioVenta] = useState(0);
  
  // Estados para modal de App móvil
  const [showModalAppMovil, setShowModalAppMovil] = useState(false);
  
  // Hook para impresión
  const { printTicket, isPrinting } = usePrintTicket();
  const [itemComprobanteSelect, setItemComprobanteSelect] = useState(null);
  const [stateBuscadorClientes, setStateBuscadorClientes] = useState(false);
  const [setBuscador] = useState("");
  
  const fechaActual = useFormattedDate();

  // Stores
  const { datausuarios } = useUsuariosStore();
  const { dataempresa } = useEmpresaStore();
  const { tipocobro, idventa, confirmarVenta, resetState: resetVentasState, setStatePantallaCobro } = useVentasStore();
  const { total, datadetalleventa, mostrardetalleventa } = useDetalleVentasStore();
  const { dataMetodosPago } = useMetodosPagoStore();
  const { dataCierreCaja } = useCierreCajaStore();
  const { insertarMovCaja } = useMovCajaStore();
  const { dataImpresorasPorCaja } = useImpresorasStore();
  const { cliproItemSelect, selectCliPro, dataBuscadorcliente } = useClientesProveedoresStore();
  const { dataComprobantes } = useSerializacionStore();
  const { setTipo: setTipocliente } = useClientesProveedoresStore();
  const { setStateClose, setAccion, stateClose, accion, setIsExploding } = useGlobalStore();

  // Query client
  const queryClient = useQueryClient();

  // Mutation para confirmar venta
  const mutation = useMutation({
    mutationKey: ["confirmar venta"],
    mutationFn: async () => {
      // Si el método de pago es App móvil, mostrar modal directamente
      if (tipocobro && tipocobro === 'App móvil') {
        setShowModalAppMovil(true);
        return; // No continuar con la venta hasta que se valide en el modal
      }
      
      if (restante === 0) {
        
        // Validar que se haya seleccionado un comprobante
        if (!itemComprobanteSelect) {
          toast.error("Debes seleccionar un tipo de comprobante");
          return;
        }
        
        const pventas = {
          _id_venta: idventa,
          _id_usuario: datausuarios?.id,
          _vuelto: vuelto,
          _id_tipo_comprobante: itemComprobanteSelect?.id_tipo_comprobante,
          _serie: itemComprobanteSelect?.serie,
          _id_sucursal: dataCierreCaja?.caja?.id_sucursal,
          _id_cliente: cliproItemSelect?.id || null,
          _fecha: fechaActual,
          _monto_total: total,
        };
        
        console.log("confirmarVenta", pventas);
        const dataVentaConfirmada = await confirmarVenta(pventas);
        const nuevosMetodosPago = [];
        
        // Insertar en MovCaja solo los métodos de pago con monto mayor a 0
        for (const [tipo, monto] of Object.entries(valoresPago)) {
          if (monto > 0) {
            const metodoPago = dataMetodosPago.find(
              (item) => item.nombre === tipo
            );
            const pmovcaja = {
              tipo_movimiento: "ingreso",
              monto: monto,
              id_metodo_pago: metodoPago?.id,
              descripcion: `Pago de venta con ${tipo}`,
              id_usuario: datausuarios?.id,
              id_cierre_caja: dataCierreCaja?.id,
              id_ventas: idventa,
              vuelto: tipo === "Efectivo" ? vuelto : 0,
            };
            await insertarMovCaja(pmovcaja);
            nuevosMetodosPago.push({ tipo, monto, vuelto });
          }
        }
        
        const pPrint = {
          dataempresa: dataempresa,
          productos: datadetalleventa,
          dataventas: dataVentaConfirmada,
          nombreComprobante: itemComprobanteSelect?.tipo_comprobantes?.nombre,
          nombrecajero: datausuarios?.nombres,
          dataCliente: cliproItemSelect,
          metodosPago: nuevosMetodosPago,
        };
        
        dataImpresorasPorCaja?.state
          ? imprimirDirectoTicket(pPrint)
          : imprimirConVentanaEmergente(pPrint);
          
        // Limpiar estado después de la venta exitosa
        queryClient.invalidateQueries(["mostrar detalle venta"]);
        toast.success("Venta procesada exitosamente");
        
        // Limpiar todos los estados del POS
        resetVentasState();
        
        // Limpiar el detalle de ventas
        await mostrardetalleventa({ id_venta: 0 });
        
        // Cerrar la pantalla de cobro
        setStatePantallaCobro({ data: [], tipocobro: "" });
      } else {
        toast.warning("Falta completar el pago, el restante tiene que ser 0");
      }
    },
    onError: (error) => {
      toast.error(`Error: ${error.message}`);
    },
  });

  // Exponer la función mutateAsync a través del ref
  useImperativeHandle(ref, () => ({
    mutateAsync: () => mutation.mutateAsync(),
  }));

  // Función para manejar cambios en los valores de pago
  const handleChangePago = (tipo, valor) => {
    const monto = parseFloat(valor) || 0;
    setValoresPago(prev => ({
      ...prev,
      [tipo]: monto
    }));
  };

  // Función para calcular vuelto y restante
  const calcularVueltoYRestante = () => {
    const sumaPagos = Object.values(valoresPago).reduce((sum, monto) => sum + monto, 0);
    const nuevoRestante = total - sumaPagos;
    const nuevoVuelto = nuevoRestante < 0 ? Math.abs(nuevoRestante) : 0;
    
    setRestante(nuevoRestante < 0 ? 0 : nuevoRestante);
    setVuelto(nuevoVuelto);
  };

  // Función para registrar nuevo cliente
  function registrarNuevoCliente() {
    const tipo = "cliente";
    setTipocliente(tipo);
    setAccion("Nuevo");
    setStateClose(true);
  }

  // Función para imprimir con ventana emergente
  const imprimirConVentanaEmergente = async (p) => {
    console.log("pprint", p);
    await ticket("print", p);
  };

  // Función para imprimir directo
  const imprimirDirectoTicket = async (p) => {
    const result = await printTicket(p, {
      useDirectPrint: true,
      printerName: dataImpresorasPorCaja?.name
    });
    
    if (!result.success) {
      console.error("Error en impresión:", result.error);
    }
  };

  // Función para procesar venta con App móvil
  const procesarVentaAppMovil = async (datosModal) => {
    try {
      // Si el modal ya procesó el cobro, usar esos datos
      if (datosModal && datosModal.yaProcesado) {
        console.log("🔍 Modal ya procesó el cobro, usando datos existentes");
        console.log("🔍 Datos del modal:", datosModal);
        
        // Primero necesitamos confirmar la venta para obtener el ID
        const pventas = {
          _id_venta: idventa,
          _id_usuario: datausuarios?.id,
          _vuelto: vuelto,
          _id_tipo_comprobante: itemComprobanteSelect?.id_tipo_comprobante,
          _serie: itemComprobanteSelect?.serie,
          _id_sucursal: dataCierreCaja?.caja?.id_sucursal,
          _id_cliente: cliproItemSelect?.id || null,
          _fecha: fechaActual,
          _monto_total: total,
        };
        
        const dataVentaConfirmada = await confirmarVenta(pventas);
        const idVentaNumero = dataVentaConfirmada.id || dataVentaConfirmada[0]?.id;
        
        // Continuar con el resto del proceso usando los datos del modal
        const uidCliente = datosModal.cliente?.id_auth_supabase || datosModal.uid;
        const resultadoCobro = datosModal.resultadoCredito;
        const tipoPago = datosModal.tipoPago;
        
        // Insertar movimiento de caja
        const metodoPago = dataMetodosPago.find(item => item.nombre === "App móvil");
        const descripcionMovimiento = tipoPago === 'credito' 
          ? `Pago de venta con App móvil (CRÉDITO) - UID: ${uidCliente}`
          : `Pago de venta con App móvil - UID: ${uidCliente}`;
          
        const pmovcaja = {
          tipo_movimiento: "ingreso",
          monto: total,
          id_metodo_pago: metodoPago?.id,
          descripcion: descripcionMovimiento,
          id_usuario: datausuarios?.id,
          id_cierre_caja: dataCierreCaja?.id,
          id_ventas: idVentaNumero,
          vuelto: 0,
        };
        await insertarMovCaja(pmovcaja);
        
        // Mensaje de éxito según el tipo de pago
        if (tipoPago === 'credito') {
          toast.success(`✅ Venta procesada exitosamente con App móvil (CRÉDITO)
          💳 Nueva deuda: $${resultadoCobro.deudaNueva?.toLocaleString() || total.toLocaleString()}
          💰 Monto agregado a deuda: $${total.toLocaleString()}`);
        } else {
          toast.success(`✅ Venta procesada exitosamente con App móvil
          💰 Saldo descontado: $${resultadoCobro.montoDescontado?.toLocaleString() || total.toLocaleString()}
          💳 Saldo restante: $${resultadoCobro.saldoNuevo?.toLocaleString() || 'N/A'}`);
        }
        
        // Limpiar estados y cerrar modal
        queryClient.invalidateQueries(["mostrar detalle venta"]);
        resetVentasState();
        setShowModalAppMovil(false);
        return;
      }
      
      // Si no hay datos del modal o no fue procesado, usar el flujo normal
      const uidCliente = typeof datosModal === 'string' ? datosModal : datosModal?.uid;
      
      // Validar que se haya seleccionado un comprobante
      if (!itemComprobanteSelect) {
        toast.error("Debes seleccionar un tipo de comprobante");
        return;
      }
      
      // Primero confirmar la venta para obtener el ID
      const pventas = {
        _id_venta: idventa,
        _id_usuario: datausuarios?.id,
        _vuelto: vuelto,
        _id_tipo_comprobante: itemComprobanteSelect?.id_tipo_comprobante,
        _serie: itemComprobanteSelect?.serie,
        _id_sucursal: dataCierreCaja?.caja?.id_sucursal,
        _id_cliente: cliproItemSelect?.id || null,
        _fecha: fechaActual,
        _monto_total: total,
      };
      
      console.log("🔍 === INICIO PROCESAMIENTO VENTA ===");
      console.log("🔍 Parámetros para confirmarVenta:", pventas);
      console.log("🔍 Tipo de pventas:", typeof pventas);
      console.log("🔍 Estructura de pventas:", JSON.stringify(pventas, null, 2));
      
      let idVentaNumero; // Declarar la variable fuera del try-catch
      let dataVentaConfirmada; // Declarar la variable fuera del try-catch
      
      try {
        console.log("🔍 Llamando a confirmarVenta...");
        dataVentaConfirmada = await confirmarVenta(pventas);
        
        console.log("🔍 === RESPUESTA DE CONFIRMAR VENTA ===");
        console.log("🔍 Respuesta completa:", dataVentaConfirmada);
        console.log("🔍 Tipo de respuesta:", typeof dataVentaConfirmada);
        console.log("🔍 Es array?", Array.isArray(dataVentaConfirmada));
        console.log("🔍 Es null?", dataVentaConfirmada === null);
        console.log("🔍 Es undefined?", dataVentaConfirmada === undefined);
        
        if (dataVentaConfirmada) {
          console.log("🔍 Propiedades del objeto:", Object.keys(dataVentaConfirmada));
          console.log("🔍 ID directo:", dataVentaConfirmada.id);
          console.log("🔍 Tipo del ID directo:", typeof dataVentaConfirmada.id);
          
          if (Array.isArray(dataVentaConfirmada)) {
            console.log("🔍 Es array, primer elemento:", dataVentaConfirmada[0]);
            console.log("🔍 ID del primer elemento:", dataVentaConfirmada[0]?.id);
            console.log("🔍 Tipo del ID del primer elemento:", typeof dataVentaConfirmada[0]?.id);
          }
          
          if (dataVentaConfirmada.data) {
            console.log("🔍 Tiene propiedad data:", dataVentaConfirmada.data);
            console.log("🔍 ID en data:", dataVentaConfirmada.data.id);
            console.log("🔍 Tipo del ID en data:", typeof dataVentaConfirmada.data.id);
          }
          
          console.log("🔍 Otras propiedades posibles:");
          console.log("🔍 venta_id:", dataVentaConfirmada.venta_id);
          console.log("🔍 _id:", dataVentaConfirmada._id);
          console.log("🔍 ventaId:", dataVentaConfirmada.ventaId);
          console.log("🔍 VentaId:", dataVentaConfirmada.VentaId);
        }
        
        console.log("🔍 Estructura completa JSON:", JSON.stringify(dataVentaConfirmada, null, 2));
        
        // Validar que la venta se haya confirmado correctamente
        if (!dataVentaConfirmada) {
          throw new Error("La venta no se confirmó correctamente. No se recibió respuesta.");
        }
        
        // Buscar el ID en diferentes campos posibles
        let idVenta = dataVentaConfirmada.id || 
                     dataVentaConfirmada[0]?.id || 
                     dataVentaConfirmada.data?.id ||
                     dataVentaConfirmada.venta_id ||
                     dataVentaConfirmada._id ||
                     dataVentaConfirmada.ventaId ||
                     dataVentaConfirmada.VentaId;
        
        console.log("🔍 === BÚSQUEDA DEL ID ===");
        console.log("🔍 ID encontrado:", idVenta);
        console.log("🔍 Tipo del ID encontrado:", typeof idVenta);
        console.log("🔍 Es null?", idVenta === null);
        console.log("🔍 Es undefined?", idVenta === undefined);
        console.log("🔍 Es string?", typeof idVenta === 'string');
        console.log("🔍 Es number?", typeof idVenta === 'number');
        console.log("🔍 Valor como string:", String(idVenta));
        console.log("🔍 Valor como number:", Number(idVenta));
        
        if (!idVenta) {
          throw new Error("La venta no se confirmó correctamente. ID de venta no disponible en ningún campo.");
        }
        
        // Validar que el ID sea un número válido
        idVentaNumero = parseInt(idVenta);
        console.log("🔍 ID convertido a número:", idVentaNumero);
        console.log("🔍 Es NaN?", isNaN(idVentaNumero));
        
        if (isNaN(idVentaNumero)) {
          throw new Error(`ID de venta no es un número válido: ${idVenta} (tipo: ${typeof idVenta})`);
        }
        
        console.log("🔍 === ID VÁLIDO ENCONTRADO ===");
        console.log("🔍 ID final:", idVentaNumero);
        
      } catch (error) {
        console.error("🔍 === ERROR EN CONFIRMAR VENTA ===");
        console.error("🔍 Error:", error);
        console.error("🔍 Mensaje:", error.message);
        console.error("🔍 Stack:", error.stack);
        throw error;
      }
      
      // Ahora cobrar con la billetera del cliente
      console.log("🔍 === INICIANDO COBRO CON BILLETERA ===");
      console.log("🔍 UID:", uidCliente);
      console.log("🔍 Monto:", total);
      console.log("🔍 ID Venta:", idVentaNumero);
      
      let resultadoCobro;
      let tipoPago = 'saldo'; // Por defecto es pago con saldo
      
      try {
        console.log("🔍 Llamando a cobrarConBilletera...");
        resultadoCobro = await cobrarConBilletera({ 
          uid: uidCliente, 
          monto: total, 
          idVenta: idVentaNumero 
        });
        console.log("🔍 === RESULTADO DEL COBRO ===");
        console.log("🔍 Resultado completo:", resultadoCobro);
        console.log("🔍 Success:", resultadoCobro?.success);
        console.log("🔍 Saldo anterior:", resultadoCobro?.saldoAnterior);
        console.log("🔍 Saldo nuevo:", resultadoCobro?.saldoNuevo);
        console.log("🔍 Monto descontado:", resultadoCobro?.montoDescontado);
        
        if (!resultadoCobro || !resultadoCobro.success) {
          throw new Error("El cobro no se completó exitosamente");
        }
      } catch (errorCobro) {
        console.error("🔍 === ERROR EN COBRO CON BILLETERA ===");
        console.error("🔍 Error:", errorCobro);
        console.error("🔍 Mensaje:", errorCobro.message);
        
        // Si es error de saldo insuficiente, intentar cobro con crédito
        if (errorCobro.message.includes('Saldo insuficiente')) {
          console.log("🔍 Saldo insuficiente, intentando cobro con crédito...");
          
          try {
            resultadoCobro = await cobrarConCredito({
              uid: uidCliente,
              monto: total,
              idVenta: idVentaNumero
            });
            
            if (resultadoCobro.success) {
              tipoPago = 'credito';
              console.log("✅ Cobro con crédito exitoso:", resultadoCobro);
            } else {
              throw new Error(resultadoCobro.message || 'Error en cobro con crédito');
            }
          } catch (errorCredito) {
            console.error("❌ Error en cobro con crédito:", errorCredito);
            throw errorCredito;
          }
        } else {
          // Otros errores, ejecutar diagnóstico
          console.log("🔍 Ejecutando diagnóstico automático...");
          try {
            const estadoRLS = await verificarEstadoRLS();
            console.log("🔍 Estado RLS:", estadoRLS);
            
            if (estadoRLS.rlsBloqueando) {
              console.log("🔍 RLS está bloqueando, intentando solucionar...");
              const solucion = await solucionarRLSBilleteras();
              console.log("🔍 Resultado solución RLS:", solucion);
            }
            
            const diagnostico = await diagnosticarBilleteras(uidCliente);
            console.log("🔍 Resultado diagnóstico:", diagnostico);
            
          } catch (errorDiagnostico) {
            console.error("🔍 Error en diagnóstico:", errorDiagnostico);
          }
          
          throw errorCobro;
        }
      }
      
      // Insertar movimiento de caja para App móvil
      const metodoPago = dataMetodosPago.find(item => item.nombre === "App móvil");
      const descripcionMovimiento = tipoPago === 'credito' 
        ? `Pago de venta con App móvil (CRÉDITO) - UID: ${uidCliente}`
        : `Pago de venta con App móvil - UID: ${uidCliente}`;
        
      const pmovcaja = {
        tipo_movimiento: "ingreso",
        monto: total,
        id_metodo_pago: metodoPago?.id,
        descripcion: descripcionMovimiento,
        id_usuario: datausuarios?.id,
        id_cierre_caja: dataCierreCaja?.id,
        id_ventas: idVentaNumero,
        vuelto: 0,
      };
      await insertarMovCaja(pmovcaja);
      
      const pPrint = {
        dataempresa: dataempresa,
        productos: datadetalleventa,
        dataventas: dataVentaConfirmada,
        nombreComprobante: itemComprobanteSelect?.tipo_comprobantes?.nombre,
        nombrecajero: datausuarios?.nombres,
        dataCliente: cliproItemSelect,
        metodosPago: [{ tipo: "App móvil", monto: total, vuelto: 0 }],
      };
      
      dataImpresorasPorCaja?.state
        ? imprimirDirectoTicket(pPrint)
        : imprimirConVentanaEmergente(pPrint);
        
      // Limpiar estado después de la venta exitosa
      queryClient.invalidateQueries(["mostrar detalle venta"]);
      // Mensaje de éxito según el tipo de pago
      if (tipoPago === 'credito') {
        toast.success(`✅ Venta procesada exitosamente con App móvil (CRÉDITO)
        💳 Nueva deuda: $${resultadoCobro.deudaNueva?.toLocaleString() || total.toLocaleString()}
        💰 Monto agregado a deuda: $${total.toLocaleString()}`);
      } else {
        toast.success(`✅ Venta procesada exitosamente con App móvil
        💰 Saldo descontado: $${resultadoCobro.montoDescontado?.toLocaleString() || total.toLocaleString()}
        💳 Saldo restante: $${resultadoCobro.saldoNuevo?.toLocaleString() || 'N/A'}`);
      }
      
      // Limpiar todos los estados del POS
      resetVentasState();
      
      // Limpiar el detalle de ventas
      await mostrardetalleventa({ id_venta: 0 });
      
      // Cerrar la pantalla de cobro
      setStatePantallaCobro({ data: [], tipocobro: "" });
      
      // Cerrar el modal
      setShowModalAppMovil(false);
      
    } catch (error) {
      console.error("❌ Error procesando venta App móvil:", error);
      
      // Mensaje de error más detallado
      let mensajeError = `❌ Error al procesar pago App móvil: ${error.message}`;
      
      if (error.message.includes('Saldo insuficiente')) {
        mensajeError = `❌ Saldo insuficiente en la billetera del cliente`;
      } else if (error.message.includes('Usuario o billetera no encontrada')) {
        mensajeError = `❌ Cliente no encontrado o sin billetera registrada`;
      } else if (error.message.includes('bigint')) {
        mensajeError = `❌ Error de datos: Verifica que la venta se haya confirmado correctamente`;
      } else if (error.message.includes('RLS')) {
        mensajeError = `❌ Error de permisos: Contacta al administrador del sistema`;
      }
      
      toast.error(`${mensajeError}
      
      🔍 Detalles técnicos:
      • UID: ${uidCliente?.substring(0, 8)}...
      • Monto: $${total}
      • Error: ${error.message}
      
      💡 Soluciones:
      • Verifica la conexión a internet
      • Confirma que el cliente tenga saldo suficiente
      • Intenta nuevamente`);
    }
  };

  // useEffect para recalcular cuando los valores cambian
  useEffect(() => {
    if (tipocobro !== "Mixto" && valoresPago[tipocobro] != total) {
      setValoresPago((prev) => ({
        ...prev,
        [tipocobro]: total,
      }));
    }
  }, [tipocobro, total]);

  useEffect(() => {
    calcularVueltoYRestante();
  }, [precioVenta, tipocobro, valoresPago]);

  // Inicializar valores de pago cuando cambia el tipo de cobro
  useEffect(() => {
    console.log('🔍 tipocobro actual:', tipocobro);
    
    if (tipocobro && tipocobro !== "Mixto") {
      setValoresPago(prev => ({
        ...prev,
        [tipocobro]: total
      }));
    }
    
    // Si se selecciona App móvil, limpiar el UID anterior
    if (tipocobro && tipocobro === 'App móvil') {
      console.log('✅ App móvil detectado, limpiando UID');
      setUidAppMovil("");
    }
  }, [tipocobro, total]);

  // Seleccionar automáticamente "Factura" cuando se cargan los comprobantes
  useEffect(() => {
    if (dataComprobantes && dataComprobantes.length > 0 && !itemComprobanteSelect) {
      const factura = dataComprobantes.find(item => 
        item?.tipo_comprobantes?.nombre?.toLowerCase().includes('factura')
      );
      if (factura) {
        setItemComprobanteSelect(factura);
      } else {
        // Si no hay factura, seleccionar el primer comprobante disponible
        setItemComprobanteSelect(dataComprobantes[0]);
      }
    }
  }, [dataComprobantes, itemComprobanteSelect]);

  return (
    <Container>
      {mutation.isPending ? (
        <span>guardando...🐖</span>
      ) : (
        <>
          {mutation.isError && <span>error: {mutation.error.message}</span>}
          <section className="area1">
            <span className="tipocobro">{tipocobro}</span>
            <section>
              <span>
                {itemComprobanteSelect?.tipo_comprobantes?.nombre}:{" "}
                <strong>
                  {itemComprobanteSelect?.serie}-
                  {itemComprobanteSelect?.correlativo}{" "}
                </strong>{" "}
              </span>
            </section>

            {/* Botones de comprobantes ocultos - se selecciona automáticamente Factura */}
            {/* <section className="areacomprobantes">
              {dataComprobantes?.map((item, index) => {
                return (
                  <article className="box" key={index}>
                    <Btn1
                      titulo={item?.tipo_comprobantes?.nombre}
                      border="0"
                      height="70px"
                      width="100%"
                      funcion={() => setItemComprobanteSelect(item)}
                    />
                  </article>
                );
              })}
            </section> */}
            <span>cliente</span>
            <EditButton
              onClick={() => setStateBuscadorClientes(!stateBuscadorClientes)}
            >
              <Icon className=" icono" icon="lets-icons:edit-fill" />
            </EditButton>
            <span className="cliente">{cliproItemSelect?.nombres}</span>
          </section>
          <Linea />
          <section className="area2">
            {dataMetodosPago?.map((item, index) => {
              console.log('🔍 Método de pago:', item.nombre, 'tipocobro:', tipocobro);
              
              if ((tipocobro === "Mixto" && item.nombre !== "Mixto") ||
                  (tipocobro === item.nombre && item.nombre !== "Mixto")) {
                // Si el método es App móvil, mostrar mensaje informativo
                if (item.nombre === "App móvil") {
                  console.log('✅ Mostrando mensaje para App móvil');
                  return (
                    <div key={index} style={{ 
                      textAlign: 'center', 
                      padding: '20px', 
                      backgroundColor: '#f8f9fa', 
                      borderRadius: '8px',
                      border: '2px dashed #007bff',
                      margin: '10px 0'
                    }}>
                      <p style={{ margin: '0', color: '#007bff', fontWeight: 'bold' }}>
                        📱 Pago con App Móvil
                      </p>
                      <p style={{ margin: '5px 0 0 0', color: '#6c757d', fontSize: '14px' }}>
                        Presiona COBRAR para escanear el UID del cliente
                      </p>
                    </div>
                  );
                }
                // Otros métodos de pago
                return (
                  <InputText textalign="center" key={index}>
                    <input
                      onChange={e => handleChangePago(item.nombre, e.target.value)}
                      defaultValue={tipocobro === item.nombre ? total : ""}
                      className="form__field"
                      type="number"
                      disabled={tipocobro === "Mixto" || tipocobro === "Efectivo" ? false : true}
                    />
                    <label className="form__label">{item.nombre} </label>
                  </InputText>
                );
              }
              return null;
            })}
          </section>
          <Linea />
          <section className="area3">
            <article className="etiquetas">
              <span className="total">Total: </span>
              <span>Vuelto: </span>
              <span>Restante: </span>
            </article>
            <article>
              <span className="total">
                {FormatearNumeroDinero(
                  total,
                  dataempresa?.currency,
                  dataempresa?.iso
                )}
              </span>
              <span>
                {FormatearNumeroDinero(
                  vuelto,
                  dataempresa?.currency,
                  dataempresa?.iso
                )}
              </span>
              <span>
                {FormatearNumeroDinero(
                  restante,
                  dataempresa?.currency,
                  dataempresa?.iso
                )}
              </span>
            </article>
          </section>
          <Linea />
          <section className="area4">
            <Btn1
              funcion={() => mutation.mutateAsync()}
              border="2px"
              titulo="COBRAR (enter)"
              bgcolor="#0aca21"
              color="#ffffff"
              width="100%"
            />
          </section>
          {stateBuscadorClientes && (
            <PanelBuscador
              funcion={registrarNuevoCliente}
              selector={selectCliPro}
              setBuscador={setBuscador}
              displayField="nombres"
              data={dataBuscadorcliente}
              setStateBuscador={() =>
                setStateBuscadorClientes(!stateBuscadorClientes)
              }
            />
          )}
          {stateClose && (
            <RegistrarClientesProveedores
              setIsExploding={setIsExploding}
              accion={accion}
              onClose={() => setStateClose(false)}
            />
          )}
          
          {/* Modal para validación de App móvil */}
          <ModalValidacionAppMovil
            isOpen={showModalAppMovil}
            onClose={() => setShowModalAppMovil(false)}
            onConfirm={procesarVentaAppMovil}
            montoTotal={total}
            isLoading={mutation.isPending}
            uidInicial={uidAppMovil}
          />
        </>
      )}
    </Container>
  );
});

const Container = styled.div`
  position: relative;
  box-sizing: border-box;
  width: 400px;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 2px 2px 15px 0px #e2e2e2;
  gap: 12px;
  display: flex;
  flex-direction: column;
  background-color: #ffffff;
  color: #000;
  min-height: 100%;
  align-items: center;
  justify-content: center;
  font-size: 22px;

  input {
    color: #000 !important;
    font-weight: 700;
  }
  &:before,
  &:after {
    content: "";
    position: absolute;
    left: 5px;
    height: 6px;
    width: 380px;
  }
  &:before {
    top: -5px;
    background: radial-gradient(
        circle,
        transparent,
        transparent 50%,
        #fbfbfb 50%,
        #fbfbfb 100%
      ) -7px -8px / 16px 16px repeat-x;
  }
  &:after {
    bottom: -5px;
    background: radial-gradient(
        circle,
        transparent,
        transparent 50%,
        #fbfbfb 50%,
        #fbfbfb 100%
      ) -7px -2px / 16px 16px repeat-x;
  }
  .area1 {
    display: flex;
    flex-direction: column;
    align-items: center;
    .areacomprobantes {
      display: flex;
      flex-wrap: wrap;
      gap: 10px;
      padding: 10px;
      .box {
        flex: 1 1 40%;
        display: flex;
        gap: 10px;
      }
    }
    .tipocobro {
      position: absolute;
      right: 6px;
      top: 6px;
      background-color: rgba(233, 6, 184, 0.2);
      padding: 5px;
      color: #e61eb1;
      border-radius: 5px;
      font-size: 15px;
      font-weight: 650;
    }
    .cliente {
      font-weight: 700;
    }
  }
  .area2 {
    input {
      font-size: 40px;
    }
  }
  .area3 {
    display: flex;
    justify-content: space-between;
    width: 100%;

    article {
      display: flex;
      flex-direction: column;
    }
    .total {
      font-weight: 700;
    }
    .etiquetas {
      text-align: end;
    }
  }
`;

const Linea = styled.span`
  width: 100%;
  border-bottom: dashed 1px #d4d4d4;
`;

const EditButton = styled.button`
  background-color: #62c6f7;
  border: none;
  border-radius: 50%;
  cursor: pointer;
  width: 30px;
  height: 30px;
  display: flex;
  justify-content: center;
  align-items: center;
  margin: auto;
  .icono {
    font-size: 20px;
  }
`;