// ============================================================================
// ENDPOINT PARA VERIFICACIÓN FACIAL EN EL SERVIDOR POS
// ============================================================================
// Este archivo es un ejemplo de cómo implementar el endpoint en tu servidor POS
// Colócalo en tu proyecto React/Node.js del POS

const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Configurar almacenamiento de multer
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    // Crear directorio si no existe
    const uploadDir = path.join(__dirname, 'uploads', 'faces');
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    // Generar nombre único para el archivo
    const userId = req.body.user_id;
    const timestamp = Date.now();
    const extension = path.extname(file.originalname);
    const filename = `face_${userId}_${timestamp}${extension}`;
    cb(null, filename);
  }
});

// Filtros para validar archivo
const fileFilter = (req, file, cb) => {
  // Validar que sea una imagen
  if (file.mimetype.startsWith('image/')) {
    cb(null, true);
  } else {
    cb(new Error('Solo se permiten archivos de imagen'), false);
  }
};

// Configurar multer
const upload = multer({
  storage: storage,
  fileFilter: fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024 // 5MB máximo
  }
});

// Router para las rutas de verificación facial
const faceVerificationRouter = express.Router();

// Middleware para logging
faceVerificationRouter.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] Face Verification API: ${req.method} ${req.path}`);
  next();
});

// POST: Subir imagen facial
faceVerificationRouter.post('/upload', upload.single('face_image'), async (req, res) => {
  try {
    // Validar que se subió el archivo
    if (!req.file) {
      return res.status(400).json({
        success: false,
        error: 'No se recibió ninguna imagen'
      });
    }

    // Obtener datos del usuario desde el body
    const {
      user_id,
      user_email,
      user_name,
      supabase_id
    } = req.body;

    // Validar datos requeridos
    if (!user_id || !user_email || !supabase_id) {
      return res.status(400).json({
        success: false,
        error: 'Faltan datos requeridos del usuario'
      });
    }

    // Información del archivo subido
    const fileInfo = {
      originalName: req.file.originalname,
      filename: req.file.filename,
      path: req.file.path,
      size: req.file.size,
      mimetype: req.file.mimetype
    };

    // Ruta relativa para almacenar en la base de datos
    const relativePath = `/uploads/faces/${req.file.filename}`;

    // Registrar en base de datos (si tienes una tabla para esto)
    // await registrarVerificacionFacial({
    //   userId: user_id,
    //   email: user_email,
    //   imagePath: relativePath,
    //   supabaseId: supabase_id,
    //   ipAddress: req.ip,
    //   userAgent: req.get('User-Agent')
    // });

    // Log para auditoría
    console.log('Imagen facial recibida:', {
      userId: user_id,
      email: user_email,
      filename: req.file.filename,
      size: req.file.size,
      ip: req.ip,
      timestamp: new Date().toISOString()
    });

    // Respuesta exitosa
    res.json({
      success: true,
      message: 'Imagen facial guardada exitosamente',
      data: {
        image_path: relativePath,
        file_info: fileInfo,
        user_info: {
          id: user_id,
          email: user_email,
          name: user_name
        }
      }
    });

  } catch (error) {
    console.error('Error procesando imagen facial:', error);
    
    // Eliminar archivo si hubo error
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }

    res.status(500).json({
      success: false,
      error: 'Error interno del servidor',
      details: error.message
    });
  }
});

// GET: Obtener imagen facial por usuario
faceVerificationRouter.get('/image/:userId', (req, res) => {
  try {
    const { userId } = req.params;
    
    // Buscar imagen más reciente del usuario
    const uploadsDir = path.join(__dirname, 'uploads', 'faces');
    const files = fs.readdirSync(uploadsDir);
    
    const userFiles = files.filter(file => 
      file.startsWith(`face_${userId}_`)
    ).sort().reverse(); // Más reciente primero

    if (userFiles.length === 0) {
      return res.status(404).json({
        success: false,
        error: 'No se encontró imagen facial para este usuario'
      });
    }

    const latestFile = userFiles[0];
    const filePath = path.join(uploadsDir, latestFile);

    // Verificar que el archivo existe
    if (!fs.existsSync(filePath)) {
      return res.status(404).json({
        success: false,
        error: 'Archivo de imagen no encontrado'
      });
    }

    // Enviar el archivo
    res.sendFile(filePath);

  } catch (error) {
    console.error('Error obteniendo imagen facial:', error);
    res.status(500).json({
      success: false,
      error: 'Error interno del servidor'
    });
  }
});

// GET: Verificar estado de verificación facial
faceVerificationRouter.get('/status/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    
    // Aquí podrías consultar tu base de datos para verificar el estado
    // const verificationStatus = await getVerificationStatus(userId);
    
    // Por ahora, simulamos verificando si existe el archivo
    const uploadsDir = path.join(__dirname, 'uploads', 'faces');
    const files = fs.readdirSync(uploadsDir);
    const hasImage = files.some(file => file.startsWith(`face_${userId}_`));

    res.json({
      success: true,
      data: {
        user_id: userId,
        has_face_verification: hasImage,
        verification_completed: hasImage,
        last_verification: hasImage ? new Date().toISOString() : null
      }
    });

  } catch (error) {
    console.error('Error verificando estado:', error);
    res.status(500).json({
      success: false,
      error: 'Error interno del servidor'
    });
  }
});

// Función auxiliar para registrar en base de datos (ejemplo)
async function registrarVerificacionFacial(data) {
  // Implementar según tu base de datos
  // Ejemplo con base de datos SQL:
  /*
  const query = `
    INSERT INTO verificaciones_faciales 
    (user_id, email, image_path, supabase_id, ip_address, user_agent, created_at)
    VALUES (?, ?, ?, ?, ?, ?, NOW())
  `;
  
  await db.execute(query, [
    data.userId,
    data.email,
    data.imagePath,
    data.supabaseId,
    data.ipAddress,
    data.userAgent
  ]);
  */
}

// Exportar el router
module.exports = faceVerificationRouter;

// ============================================================================
// INSTRUCCIONES DE USO:
// ============================================================================
/*

1. Instalar dependencias en tu proyecto POS:
   npm install multer

2. En tu app principal (app.js o server.js), agregar:
   const faceVerificationRouter = require('./pos_face_verification_endpoint');
   app.use('/api/face-verification', faceVerificationRouter);

3. Asegúrate de tener los middlewares necesarios:
   app.use(express.json());
   app.use(express.urlencoded({ extended: true }));

4. Opcional: Servir imágenes estáticamente:
   app.use('/uploads', express.static('uploads'));

5. Configurar CORS si es necesario:
   app.use(cors({
     origin: ['http://localhost:3000', 'tu-dominio.com'],
     credentials: true
   }));

6. En el archivo de configuración de Flutter, actualizar la URL:
   static const String _posServerUrl = 'http://tu-servidor.com';

*/
