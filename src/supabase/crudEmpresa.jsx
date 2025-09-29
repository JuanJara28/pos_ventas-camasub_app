import Swal from "sweetalert2";
import { supabase } from "../index";
import { InsertarMetodosPagoDefault } from "./crudMetodosPago";
const tabla = "empresa";
export async function InsertarEmpresa(p) {
  const { data, error } = await supabase
    .from(tabla)
    .insert(p)
    .select()
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  
  // Crear métodos de pago por defecto para la empresa nueva
  if (data && data.id) {
    try {
      await InsertarMetodosPagoDefault(data.id);
      console.log("Métodos de pago por defecto creados para empresa:", data.id);
    } catch (metodosError) {
      console.error("Error creando métodos de pago por defecto:", metodosError);
      // No lanzamos el error para no interrumpir la creación de la empresa
    }
  }
  
  return data;
}

export async function MostrarEmpresaXidsuario(p) {
  const { data } = await supabase.rpc("mostrarempresaxiduser", p).maybeSingle();
  return data;
}
export async function EditarMonedaEmpresa(p){
  const {error}= await supabase.from(tabla).update(p).eq("id",p.id)
  if(error){
    throw new Error(error.message);
  }
}
export async function EditarLogoEmpresa(p){
  const {error}= await supabase.from(tabla).update(p).eq("id",p.id)
  if(error){
    throw new Error(error.message);
  }
}
export async function EditarEmpresa(p,fileold,filenew){
  const {error}= await supabase.from(tabla).update(p).eq("id",p.id)
  if(error){
    throw new Error(error.message);
  }
  if( filenew!=="-" && filenew.size !==undefined){
    if(fileold!="-"){
      await EditarIconoStorage(p.id,filenew)
    }else{
      const dataImagen = await subirImagen(p.id,filenew)
      const plogoeditar={
        logo:dataImagen.publicUrl,
        id:p.id
      }
      await EditarLogoEmpresa(plogoeditar)
    }
  }
}

export async function EditarIconoStorage(id,file){
  const ruta = "empresa/"+id
  await supabase.storage.from("imagenes").update(ruta,file,{
    cacheControl:"0",
    upsert:true
  })
}
async function subirImagen (idempresa,file){
  const ruta = "empresa/"+idempresa
  const {data, error}= await supabase.storage.from("imagenes").upload(ruta,file,{
    cacheControl:"0",
    upsert:true
  })
  if(error){
    throw new Error(error.message);
  }
  if(data){
    const {data:urlimagen} = await supabase.storage.from("imagenes").getPublicUrl(ruta)
    return urlimagen
  }

}