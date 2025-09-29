// ============================================================================
// FIREBASE FUNCTIONS PARA VERIFICACIÓN FACIAL
// ============================================================================
// Archivo para implementar en Firebase Functions

const functions = require('firebase-functions');
const admin = require('firebase-admin');
const cors = require('cors')({ origin: true });
const Busboy = require('busboy');
const path = require('path');
const os = require('os');
const fs = require('fs');

// Inicializar Firebase Admin (si no está inicializado)
if (!admin.apps.length) {
  admin.initializeApp();
}

// Función para subir imagen facial
exports.uploadFaceImage = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== 'POST') {
      return res.status(405).json({ error: 'Método no permitido' });
    }

    try {
      const busboy = new Busboy({ headers: req.headers });
      const uploads = {};
      const fields = {};
      
      busboy.on('file', (fieldname, file, filename, encoding, mimetype) => {
        console.log(`Recibiendo archivo: ${filename}`);
        
        // Validar tipo de archivo
        if (!mimetype.startsWith('image/')) {
          return res.status(400).json({ error: 'Solo se permiten imágenes' });
        }
        
        // Crear ruta temporal
        const tempFilePath = path.join(os.tmpdir(), filename);
        uploads[fieldname] = { file: tempFilePath, type: mimetype };
        
        // Guardar archivo temporalmente
        file.pipe(fs.createWriteStream(tempFilePath));
      });
      
      busboy.on('field', (fieldname, val) => {
        fields[fieldname] = val;
      });
      
      busboy.on('finish', async () => {
        try {
          // Validar campos requeridos
          const { user_id, user_email, user_name, supabase_id } = fields;
          
          if (!user_id || !user_email || !supabase_id) {
            return res.status(400).json({
              error: 'Faltan datos requeridos del usuario'
            });
          }
          
          // Obtener archivo subido
          const upload = uploads['face_image'];
          if (!upload) {
            return res.status(400).json({ error: 'No se recibió imagen' });
          }
          
          // Generar nombre único para el archivo
          const timestamp = Date.now();
          const fileName = `face_${user_id}_${timestamp}.jpg`;
          
          // Subir a Firebase Storage
          const bucket = admin.storage().bucket();
          const file = bucket.file(`face-verification/${fileName}`);
          
          await bucket.upload(upload.file, {
            destination: `face-verification/${fileName}`,
            metadata: {
              metadata: {
                userId: user_id,
                userEmail: user_email,
                uploadedAt: new Date().toISOString()
              }
            }
          });
          
          // Obtener URL pública
          const [url] = await file.getSignedUrl({
            action: 'read',
            expires: '03-01-2030' // URL válida por mucho tiempo
          });
          
          // Limpiar archivo temporal
          fs.unlinkSync(upload.file);
          
          // Log para auditoría
          console.log('Imagen facial subida:', {
            userId: user_id,
            email: user_email,
            fileName: fileName,
            url: url
          });
          
          // Respuesta exitosa
          res.json({
            success: true,
            message: 'Imagen facial guardada exitosamente',
            data: {
              image_path: `/face-verification/${fileName}`,
              image_url: url,
              file_name: fileName,
              user_info: {
                id: user_id,
                email: user_email,
                name: user_name
              }
            }
          });
          
        } catch (error) {
          console.error('Error procesando imagen:', error);
          res.status(500).json({
            success: false,
            error: 'Error interno del servidor'
          });
        }
      });
      
      busboy.end(req.rawBody);
      
    } catch (error) {
      console.error('Error en uploadFaceImage:', error);
      res.status(500).json({
        success: false,
        error: 'Error interno del servidor'
      });
    }
  });
});

// Función para obtener imagen facial
exports.getFaceImage = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== 'GET') {
      return res.status(405).json({ error: 'Método no permitido' });
    }

    try {
      const userId = req.query.userId;
      
      if (!userId) {
        return res.status(400).json({ error: 'userId requerido' });
      }
      
      // Buscar archivos del usuario en Storage
      const bucket = admin.storage().bucket();
      const [files] = await bucket.getFiles({
        prefix: `face-verification/face_${userId}_`
      });
      
      if (files.length === 0) {
        return res.status(404).json({
          success: false,
          error: 'No se encontró imagen facial para este usuario'
        });
      }
      
      // Obtener el archivo más reciente
      const latestFile = files.sort((a, b) => 
        b.metadata.timeCreated.localeCompare(a.metadata.timeCreated)
      )[0];
      
      // Obtener URL
      const [url] = await latestFile.getSignedUrl({
        action: 'read',
        expires: Date.now() + 1000 * 60 * 60 // 1 hora
      });
      
      res.json({
        success: true,
        data: {
          image_url: url,
          file_name: latestFile.name,
          uploaded_at: latestFile.metadata.timeCreated
        }
      });
      
    } catch (error) {
      console.error('Error obteniendo imagen:', error);
      res.status(500).json({
        success: false,
        error: 'Error interno del servidor'
      });
    }
  });
});

// ============================================================================
// INSTRUCCIONES DE INSTALACIÓN:
// ============================================================================
/*

1. Instalar Firebase CLI:
   npm install -g firebase-tools

2. Inicializar Functions en tu proyecto:
   firebase init functions

3. Instalar dependencias:
   cd functions
   npm install cors busboy

4. Copiar este código a functions/index.js

5. Desplegar:
   firebase deploy --only functions

6. Las URLs serán:
   - Upload: https://us-central1-pos-ventas-react-3326a.cloudfunctions.net/uploadFaceImage
   - Get: https://us-central1-pos-ventas-react-3326a.cloudfunctions.net/getFaceImage

7. Actualizar la URL en Flutter:
   static const String _posServerUrl = 'https://us-central1-pos-ventas-react-3326a.cloudfunctions.net';

*/
