import { useState } from 'react';
import { toast } from 'sonner';
import ticket from '../reports/TicketVenta';

export const usePrintTicket = () => {
  const [isPrinting, setIsPrinting] = useState(false);

  const printTicket = async (ticketData, options = {}) => {
    setIsPrinting(true);
    
    try {
      const {
        useDirectPrint = false,
        printerName = null,
        showPreview = false
      } = options;

      // Detectar entorno
      const isDevelopment = window.location.hostname === 'localhost' || 
                           window.location.hostname === '127.0.0.1';

      if (useDirectPrint && isDevelopment && printerName && printerName !== "-") {
        // Intentar impresión directa con servicio local
        try {
          const response = await ticket("b64", ticketData);
          const binaryString = atob(response.content);
          const binaryLen = binaryString.length;
          const bytes = new Uint8Array(binaryLen);
          
          for (let i = 0; i < binaryLen; i++) {
            bytes[i] = binaryString.charCodeAt(i);
          }
          
          const blob = new Blob([bytes], { type: "application/pdf" });
          const file = new File([blob], "GeneratedTicket.pdf", {
            type: "application/pdf",
          });
          
          const formData = new FormData();
          formData.append("file", file);
          formData.append("printerName", printerName);
          
          const responseApi = await fetch("http://localhost:5075/api/print-ticket", {
            method: "POST",
            body: formData,
          });
          
          if (responseApi.ok) {
            toast.success("Ticket enviado a impresión directa");
            return { success: true, method: 'direct' };
          } else {
            throw new Error("Servicio local no disponible");
          }
        } catch (localError) {
          console.warn("Servicio local no disponible, usando impresión del navegador:", localError);
          // Continuar con impresión del navegador
        }
      }

      // Impresión del navegador (funciona en desarrollo y producción)
      if (showPreview) {
        // Generar PDF para vista previa
        const response = await ticket("b64", ticketData);
        return { 
          success: true, 
          method: 'preview', 
          pdfData: response.content 
        };
      } else {
        // Impresión directa del navegador
        await ticket("print", ticketData);
        toast.success("Ticket enviado a impresión");
        return { success: true, method: 'browser' };
      }

    } catch (error) {
      console.error("Error al imprimir:", error);
      toast.error("Error al imprimir: " + error.message);
      return { success: false, error: error.message };
    } finally {
      setIsPrinting(false);
    }
  };

  return {
    printTicket,
    isPrinting
  };
};
