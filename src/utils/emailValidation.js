// Lista de correos electrónicos permitidos para acceder al POS
const CORREOS_PERMITIDOS = [
  'camaradesuboficialesensb@gmail.com'
];

/**
 * Valida si un correo electrónico está en la lista de correos permitidos
 * @param {string} email - El correo electrónico a validar
 * @returns {boolean} - true si el correo está permitido, false en caso contrario
 */
export const esCorreoPermitido = (email) => {
  if (!email || typeof email !== 'string') {
    return false;
  }
  
  // Normalizar el correo (convertir a minúsculas y quitar espacios)
  const emailNormalizado = email.toLowerCase().trim();
  
  // Verificar si el correo está en la lista de permitidos
  return CORREOS_PERMITIDOS.includes(emailNormalizado);
};

/**
 * Obtiene la lista de correos permitidos
 * @returns {string[]} - Array con los correos permitidos
 */
export const obtenerCorreosPermitidos = () => {
  return [...CORREOS_PERMITIDOS];
};

/**
 * Valida el formato de un correo electrónico
 * @param {string} email - El correo electrónico a validar
 * @returns {boolean} - true si el formato es válido, false en caso contrario
 */
export const esFormatoCorreoValido = (email) => {
  if (!email || typeof email !== 'string') {
    return false;
  }
  
  const regexCorreo = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return regexCorreo.test(email);
};
