import { useQuery } from "@tanstack/react-query";
import { ConfiguracionesTemplate, Spinner1, useUsuariosStore } from "../index";
import {useModulosStore} from "../store/ModulosStore"
import { usePermisosStore } from "../store/PermisosStore";
import { useAsignacionCajaSucursalStore } from "../store/AsignacionCajaSucursalStore";
export function Configuraciones() {
  const {datausuarios} = useUsuariosStore()
  const { mostrarPermisosConfiguracion, dataPermisosConfiguracion } = usePermisosStore();
  
  // Usar usuario temporal si no hay usuario autenticado
  const userId = datausuarios?.id || 1; // Usuario temporal con ID 1
  
  const {  isLoading, error } = useQuery({
    queryKey: ["mostrar permisos configuracion", userId],
    queryFn: ()=>mostrarPermisosConfiguracion({id_usuario: userId}),
    enabled: true, // Siempre habilitado, usa usuario temporal si es necesario
  });
  
  console.log("Debug Configuraciones:");
  console.log("- Usuario ID:", datausuarios?.id);
  console.log("- isLoading:", isLoading);
  console.log("- error:", error);
  console.log("- dataPermisosConfiguracion:", dataPermisosConfiguracion);
  
  if (isLoading) {
    return <Spinner1/>;
  }
  if(error){
    return(<span>error: {error.message}</span>)
  }
  return ( <ConfiguracionesTemplate />);
}
