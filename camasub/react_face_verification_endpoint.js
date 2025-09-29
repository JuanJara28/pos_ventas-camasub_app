// ============================================================================
// ENDPOINT PARA REACT APP EXISTENTE
// ============================================================================
// Si tu React app tiene un backend Node.js, agrega esto

// Dependencias necesarias (instalar con npm):
// npm install multer express cors

const express = require('express');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

const app = express();

// Configurar CORS
app.use(cors({
  origin: ['https://pos-ventas-react-3326a.web.app', 'http://localhost:3000'],
  credentials: true
}));

app.use(express.json());

// Configurar multer para subida de archivos
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    const uploadDir = path.join(__dirname, 'uploads', 'faces');
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    const userId = req.body.user_id;
    const timestamp = Date.now();
    const extension = path.extname(file.originalname);
    cb(null, `face_${userId}_${timestamp}${extension}`);
  }
});

const upload = multer({
  storage: storage,
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Solo se permiten imágenes'), false);
    }
  },
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB
});

// Endpoint para subir imagen facial
app.post('/api/face-verification/upload', upload.single('face_image'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        error: 'No se recibió imagen'
      });
    }

    const { user_id, user_email, user_name, supabase_id } = req.body;

    if (!user_id || !user_email || !supabase_id) {
      return res.status(400).json({
        success: false,
        error: 'Faltan datos requeridos'
      });
    }

    const relativePath = `/uploads/faces/${req.file.filename}`;

    console.log('Imagen facial recibida:', {
      userId: user_id,
      email: user_email,
      filename: req.file.filename,
      size: req.file.size
    });

    res.json({
      success: true,
      message: 'Imagen facial guardada exitosamente',
      data: {
        image_path: relativePath,
        file_info: {
          filename: req.file.filename,
          size: req.file.size,
          mimetype: req.file.mimetype
        },
        user_info: {
          id: user_id,
          email: user_email,
          name: user_name
        }
      }
    });

  } catch (error) {
    console.error('Error:', error);
    res.status(500).json({
      success: false,
      error: 'Error interno del servidor'
    });
  }
});

// Servir imágenes estáticamente
app.use('/uploads', express.static('uploads'));

// Puerto
const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`Servidor corriendo en puerto ${PORT}`);
});

// ============================================================================
// NOTA: Si usas esta opción, actualiza la URL en Flutter a:
// static const String _posServerUrl = 'https://pos-ventas-react-3326a.web.app';
// ============================================================================
