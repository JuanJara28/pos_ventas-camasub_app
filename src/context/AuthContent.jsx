import { createContext, useContext, useEffect, useState } from "react";
import { supabase } from "../supabase/supabase.config";
import {
  MostrarUsuarios,
  InsertarEmpresa,
  InsertarAdmin,
  MostrarTipoDocumentos,
  MostrarRolesXnombre,
} from "../index";
import { esCorreoPermitido } from "../utils/emailValidation";
import Swal from "sweetalert2";

const AuthContext = createContext();
export const AuthContextProvider = ({ children }) => {
  const [user, setUser] = useState([]);
  
  useEffect(() => {
    const { data } = supabase.auth.onAuthStateChange(async (event, session) => {
      if (session == null) {
        setUser(null);
        
      } else {
        // Solo validar correos permitidos si el usuario viene de Google OAuth
        // Los usuarios de login con email/contraseña pueden acceder libremente
        const isGoogleUser = session?.user?.app_metadata?.provider === 'google' || 
                           session?.user?.identities?.some(identity => identity.provider === 'google');
        
        if (isGoogleUser && !esCorreoPermitido(session?.user.email)) {
          // Cerrar sesión si el correo de Google no está permitido
          await supabase.auth.signOut();
          
          // Mostrar mensaje de error
          Swal.fire({
            title: 'Acceso Denegado',
            text: 'Tu correo electrónico de Google no está autorizado para usar este sistema.',
            icon: 'error',
            confirmButtonText: 'Entendido'
          });
          
          setUser(null);
          return;
        }
        
        setUser(session?.user);
        
        insertarDatos(session?.user.id, session?.user.email);
      }
    });
    return () => {
      data.subscription;
    };
  }, []);
  const insertarDatos = async (id_auth, correo) => {
    const response = await MostrarUsuarios({ id_auth: id_auth }); 
    if (response) {
      return;
    } else {
      await InsertarEmpresa({ id_auth: id_auth, correo: correo });
    }
  };

  return (
    <AuthContext.Provider value={{ user }}>{children}</AuthContext.Provider>
  );
};
export const UserAuth = () => {
  return useContext(AuthContext);
};
