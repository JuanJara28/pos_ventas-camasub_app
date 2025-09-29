import { create } from "zustand";
import { supabase, MostrarUsuarios, ObtenerIdAuthSupabase } from "../index";
import { useQueryClient } from "@tanstack/react-query";
import { esCorreoPermitido, esFormatoCorreoValido } from "../utils/emailValidation";

export const useAuthStore = create((set) => ({
  loginGoogle: async () => {
    await supabase.auth.signInWithOAuth({
      provider: "google",
    });
  },
  cerrarSesion: async () => {
    await supabase.auth.signOut();
 
  },
  loginEmail: async (p) => {
    // Validar formato del correo
    if (!esFormatoCorreoValido(p.email)) {
      throw new Error("Formato de correo electrónico inválido");
    }

    // NO validar correos permitidos para acceso personal - acceso libre
    const { data, error } = await supabase.auth.signInWithPassword({
      email: p.email,
      password: p.password,
    });
    if (error) {
      if (error.status === 400) {
        throw new Error("Correo o contraseña incorrectos");
      } else {
        throw new Error("Error al iniciar sesión: " + error.message);
      }
    }
    return data.user
  },
  crearUserYLogin:async(p)=>{
    // Validar formato del correo
    if (!esFormatoCorreoValido(p.email)) {
      throw new Error("Formato de correo electrónico inválido");
    }

    // NO validar correos permitidos para acceso personal - acceso libre
    const { data, error } = await supabase.auth.signUp({
      email: p.email,
      password: p.password,
      
    })
    return data.user
  },
  // obtenerIdAuthSupabase: async () => {
  //     const response = await ObtenerIdAuthSupabase();
  //     return response;
  //   },
}));
