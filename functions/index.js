// ============================================================================
// FIREBASE FUNCTIONS PARA VERIFICACIÓN FACIAL - CAMASUB WALLET
// ============================================================================

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const cors = require("cors")({origin: true});
const Busboy = require("busboy");
const path = require("path");
const os = require("os");
const fs = require("fs");

// Inicializar Firebase Admin
admin.initializeApp();

// Función para subir imagen facial
exports.uploadFaceImage = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== "POST") {
      return res.status(405).json({
        success: false,
        error: "Método no permitido",
      });
    }

    try {
      const busboy = new Busboy({headers: req.headers});
      const uploads = {};
      const fields = {};

      busboy.on("file", (fieldname, file, filename, encoding, mimetype) => {
        console.log(`Recibiendo archivo: ${filename}`);

        // Validar tipo de archivo
        if (!mimetype.startsWith("image/")) {
          return res.status(400).json({
            success: false,
            error: "Solo se permiten imágenes",
          });
        }

        // Crear ruta temporal
        const tempFilePath = path.join(os.tmpdir(), filename);
        uploads[fieldname] = {file: tempFilePath, type: mimetype};

        // Guardar archivo temporalmente
        file.pipe(fs.createWriteStream(tempFilePath));
      });

      busboy.on("field", (fieldname, val) => {
        fields[fieldname] = val;
      });

      busboy.on("finish", async () => {
        try {
          // Validar campos requeridos
          const {
            user_id: userId,
            user_email: userEmail,
            user_name: userName,
            supabase_id: supabaseId,
          } = fields;

          if (!userId || !userEmail || !supabaseId) {
            return res.status(400).json({
              success: false,
              error: "Faltan datos requeridos del usuario",
            });
          }

          // Obtener archivo subido
          const upload = uploads["face_image"];
          if (!upload) {
            return res.status(400).json({
              success: false,
              error: "No se recibió imagen",
            });
          }

          // Generar nombre único para el archivo
          const timestamp = Date.now();
          const fileName = `face_${userId}_${timestamp}.jpg`;

          // Subir a Firebase Storage
          const bucket = admin.storage().bucket();

          await bucket.upload(upload.file, {
            destination: `face-verification/${fileName}`,
            metadata: {
              metadata: {
                userId: userId,
                userEmail: userEmail,
                supabaseId: supabaseId,
                uploadedAt: new Date().toISOString(),
              },
            },
          });

          // Obtener URL de descarga
          const file = bucket.file(`face-verification/${fileName}`);
          const [url] = await file.getSignedUrl({
            action: "read",
            expires: "03-01-2030", // URL válida por mucho tiempo
          });

          // Limpiar archivo temporal
          fs.unlinkSync(upload.file);

          // Log para auditoría
          console.log("Imagen facial subida exitosamente:", {
            userId: userId,
            email: userEmail,
            fileName: fileName,
            timestamp: new Date().toISOString(),
          });

          // Respuesta exitosa
          res.json({
            success: true,
            message: "Imagen facial guardada exitosamente",
            data: {
              image_path: `/face-verification/${fileName}`,
              image_url: url,
              file_name: fileName,
              user_info: {
                id: userId,
                email: userEmail,
                name: userName,
              },
            },
          });
        } catch (error) {
          console.error("Error procesando imagen:", error);
          res.status(500).json({
            success: false,
            error: "Error interno del servidor",
            details: error.message,
          });
        }
      });

      busboy.end(req.rawBody);
    } catch (error) {
      console.error("Error en uploadFaceImage:", error);
      res.status(500).json({
        success: false,
        error: "Error interno del servidor",
      });
    }
  });
});

// Función para obtener imagen facial
exports.getFaceImage = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== "GET") {
      return res.status(405).json({
        success: false,
        error: "Método no permitido",
      });
    }

    try {
      const userId = req.query.userId;

      if (!userId) {
        return res.status(400).json({
          success: false,
          error: "userId requerido",
        });
      }

      // Buscar archivos del usuario en Storage
      const bucket = admin.storage().bucket();
      const [files] = await bucket.getFiles({
        prefix: `face-verification/face_${userId}_`,
      });

      if (files.length === 0) {
        return res.status(404).json({
          success: false,
          error: "No se encontró imagen facial para este usuario",
        });
      }

      // Obtener el archivo más reciente
      const latestFile = files.sort((a, b) =>
        b.metadata.timeCreated.localeCompare(a.metadata.timeCreated),
      )[0];

      // Obtener URL temporal
      const [url] = await latestFile.getSignedUrl({
        action: "read",
        expires: Date.now() + 1000 * 60 * 60, // 1 hora
      });

      res.json({
        success: true,
        data: {
          image_url: url,
          file_name: latestFile.name,
          uploaded_at: latestFile.metadata.timeCreated,
        },
      });
    } catch (error) {
      console.error("Error obteniendo imagen:", error);
      res.status(500).json({
        success: false,
        error: "Error interno del servidor",
      });
    }
  });
});

// Función de prueba
exports.testConnection = functions.https.onRequest((req, res) => {
  cors(req, res, () => {
    res.json({
      success: true,
      message: "Conexión exitosa con Firebase Functions",
      timestamp: new Date().toISOString(),
      project: "CamaSub Wallet - Verificación Facial",
    });
  });
});

// --------------------------------------------------------------------------
// Enviar notificación push usando Firebase Admin (HTTP Endpoint)
// POST /sendPush  { token, title, body, data? }
// --------------------------------------------------------------------------
exports.sendPush = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== "POST") {
        return res.status(405).json({
          success: false,
          error: "Método no permitido",
        });
      }

      const {token, title, body, data} = req.body || {};
      if (!token || !title || !body) {
        return res.status(400).json({
          success: false,
          error: "Campos requeridos: token, title, body",
        });
      }

      const message = {
        token,
        notification: {title, body},
        data: data || {},
        android: {
          notification: {
            sound: "default",
            color: "#1E3A8A",
            channelId: "high_importance_channel",
          },
          priority: "high",
        },
        apns: {
          payload: {
            aps: {sound: "default", badge: 1, contentAvailable: true},
          },
          headers: {
            "apns-priority": "10",
          },
        },
      };

      const response = await admin.messaging().send(message);
      return res.status(200).json({success: true, messageId: response});
    } catch (error) {
      console.error("Error enviando push:", error);
      return res.status(500).json({success: false, error: error.message});
    }
  });
});
