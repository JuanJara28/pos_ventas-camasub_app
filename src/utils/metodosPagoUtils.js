import { supabase } from "../supabase/supabase.config";

// Función para agregar "App móvil" a una empresa existente
export async function AgregarAppMovilAExistente(id_empresa) {
  try {
    // Verificar si ya existe "App móvil" para esta empresa
    const { data: existeAppMovil } = await supabase
      .from("metodos_pago")
      .select("id")
      .eq("id_empresa", id_empresa)
      .eq("nombre", "App móvil")
      .maybeSingle();

    if (existeAppMovil) {
      console.log("App móvil ya existe para esta empresa");
      return { success: true, message: "App móvil ya existe" };
    }

    // Crear "App móvil" si no existe
    const { error } = await supabase
      .from("metodos_pago")
      .insert({
        nombre: "App móvil",
        descripcion: "Pago con aplicación móvil CamaSub",
        id_empresa: id_empresa,
        estado: true,
        icono: "-"
      });

    if (error) {
      throw new Error(`Error creando App móvil: ${error.message}`);
    }

    console.log("App móvil creado exitosamente para empresa:", id_empresa);
    return { success: true, message: "App móvil creado exitosamente" };
  } catch (error) {
    console.error("Error en AgregarAppMovilAExistente:", error);
    return { success: false, error: error.message };
  }
}

// Función para verificar y crear métodos de pago faltantes
export async function VerificarYCrearMetodosPago(id_empresa) {
  const metodosRequeridos = [
    { nombre: "Efectivo", descripcion: "Pago en efectivo" },
    { nombre: "Tarjeta", descripcion: "Pago con tarjeta de crédito/débito" },
    { nombre: "Transferencia", descripcion: "Transferencia bancaria" },
    { nombre: "App móvil", descripcion: "Pago con aplicación móvil CamaSub" }
  ];

  try {
    // Obtener métodos de pago existentes
    const { data: metodosExistentes } = await supabase
      .from("metodos_pago")
      .select("nombre")
      .eq("id_empresa", id_empresa);

    const nombresExistentes = metodosExistentes?.map(m => m.nombre) || [];

    // Crear métodos faltantes
    const metodosFaltantes = metodosRequeridos.filter(
      metodo => !nombresExistentes.includes(metodo.nombre)
    );

    if (metodosFaltantes.length > 0) {
      const metodosParaCrear = metodosFaltantes.map(metodo => ({
        ...metodo,
        id_empresa: id_empresa,
        estado: true,
        icono: "-"
      }));

      const { error } = await supabase
        .from("metodos_pago")
        .insert(metodosParaCrear);

      if (error) {
        throw new Error(`Error creando métodos faltantes: ${error.message}`);
      }

      console.log(`Métodos creados para empresa ${id_empresa}:`, metodosFaltantes.map(m => m.nombre));
      return { success: true, creados: metodosFaltantes };
    }

    return { success: true, message: "Todos los métodos ya existen" };
  } catch (error) {
    console.error("Error en VerificarYCrearMetodosPago:", error);
    return { success: false, error: error.message };
  }
}
