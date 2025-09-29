import * as XLSX from 'xlsx';

/**
 * Genera y descarga un archivo Excel con la lista de usuarios con deuda
 * @param {Array} usuariosConDeuda - Array de usuarios con deuda
 */
export const descargarExcelUsuariosConDeuda = (usuariosConDeuda) => {
  try {
    // Crear un nuevo libro de trabajo
    const workbook = XLSX.utils.book_new();
    
    // Preparar los datos para el Excel
    const datosExcel = usuariosConDeuda.map(usuario => ({
      'Nombre': usuario.nombre,
      'Dependencia': usuario.dependencia,
      'Cédula': usuario.cedula,
      'Valor Deuda': usuario.valorDeuda
    }));
    
    // Crear una hoja de trabajo
    const worksheet = XLSX.utils.json_to_sheet(datosExcel);
    
    // Configurar el ancho de las columnas
    const columnWidths = [
      { wch: 30 }, // Nombre
      { wch: 35 }, // Dependencia
      { wch: 15 }, // Cédula
      { wch: 15 }  // Valor Deuda
    ];
    worksheet['!cols'] = columnWidths;
    
    // Agregar la hoja al libro
    XLSX.utils.book_append_sheet(workbook, worksheet, 'Usuarios con Deuda');
    
    // Generar el nombre del archivo con fecha actual
    const fechaActual = new Date().toISOString().split('T')[0];
    const nombreArchivo = `usuarios_con_deuda_${fechaActual}.xlsx`;
    
    // Descargar el archivo
    XLSX.writeFile(workbook, nombreArchivo);
    
    console.log('✅ Archivo Excel generado exitosamente:', nombreArchivo);
    return true;
  } catch (error) {
    console.error('❌ Error generando archivo Excel:', error);
    throw error;
  }
};

/**
 * Formatea un número como moneda colombiana
 * @param {number} valor - Valor a formatear
 * @returns {string} Valor formateado como moneda
 */
export const formatearMoneda = (valor) => {
  return new Intl.NumberFormat('es-CO', {
    style: 'currency',
    currency: 'COP',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0
  }).format(valor);
};

