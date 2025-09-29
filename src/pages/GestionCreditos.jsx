import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { CreditosService, obtenerTotalGastadoUsuariosAprobados } from '@/supabase/crudCreditos';
import { BilleterasDeudaService } from '@/supabase/crudBilleterasDeuda';
import { useToast } from '@/hooks/use-toast';
import { format } from 'date-fns';
import { es } from 'date-fns/locale';

const GestionCreditos = () => {
  const navigate = useNavigate();
  const [solicitudes, setSolicitudes] = useState([]);
  const [estadisticas, setEstadisticas] = useState({});
  const [totalGastado, setTotalGastado] = useState(0);
  const [loading, setLoading] = useState(true);
  const [filtroEstado, setFiltroEstado] = useState('todos');
  const [solicitudSeleccionada, setSolicitudSeleccionada] = useState(null);
  const [montoAprobado, setMontoAprobado] = useState('');
  const [observaciones, setObservaciones] = useState('');
  const [procesando, setProcesando] = useState(false);
  const { toast } = useToast();

  useEffect(() => {
    cargarSolicitudes();
    cargarEstadisticas();
  }, [filtroEstado]);

  const cargarSolicitudes = async () => {
    try {
      setLoading(true);
      const filtros = filtroEstado !== 'todos' ? { estado: filtroEstado } : {};
      const resultado = await CreditosService.obtenerSolicitudes(filtros);
      
      if (resultado.success) {
        setSolicitudes(resultado.data);
      } else {
        toast({
          title: 'Error',
          description: resultado.message,
          variant: 'destructive',
        });
      }
    } catch (error) {
      toast({
        title: 'Error',
        description: 'Error al cargar las solicitudes',
        variant: 'destructive',
      });
    } finally {
      setLoading(false);
    }
  };

  const cargarEstadisticas = async () => {
    try {
      const resultado = await CreditosService.obtenerEstadisticas();
      if (resultado.success) {
        setEstadisticas(resultado.data);
      }
      
      // Cargar total gastado por usuarios aprobados
      const totalGastado = await obtenerTotalGastadoUsuariosAprobados();
      setTotalGastado(totalGastado);
    } catch (error) {
      console.error('Error al cargar estadísticas:', error);
    }
  };

  const procesarSolicitud = async (solicitud, accion) => {
    try {
      setProcesando(true);
      
      const actualizacion = {
        estado: accion,
        observaciones: observaciones,
        id_usuario_aprobador: 1, // TODO: Obtener ID del usuario actual
      };

      if (accion === 'aprobado') {
        actualizacion.monto_aprobado = 999999999; // Crédito ilimitado
      }

      const resultado = await CreditosService.actualizarEstadoSolicitud(
        solicitud.id,
        actualizacion
      );

      if (resultado.success) {
        toast({
          title: 'Éxito',
          description: `Solicitud ${accion === 'aprobado' ? 'aprobada' : 'rechazada'} exitosamente`,
        });
        
        // Limpiar formulario
        setSolicitudSeleccionada(null);
        setMontoAprobado('');
        setObservaciones('');
        
        // Recargar datos
        cargarSolicitudes();
        cargarEstadisticas();
      } else {
        toast({
          title: 'Error',
          description: resultado.message,
          variant: 'destructive',
        });
      }
    } catch (error) {
      toast({
        title: 'Error',
        description: 'Error al procesar la solicitud',
        variant: 'destructive',
      });
    } finally {
      setProcesando(false);
    }
  };

  const getEstadoBadge = (estado) => {
    const estados = {
      pendiente: { color: 'bg-yellow-100 text-yellow-800', text: 'Pendiente' },
      aprobado: { color: 'bg-green-100 text-green-800', text: 'Aprobado' },
      rechazado: { color: 'bg-red-100 text-red-800', text: 'Rechazado' },
    };
    
    const estadoInfo = estados[estado] || { color: 'bg-gray-100 text-gray-800', text: estado };
    
    return (
      <Badge className={estadoInfo.color}>
        {estadoInfo.text}
      </Badge>
    );
  };

  const formatearFecha = (fecha) => {
    return format(new Date(fecha), 'dd/MM/yyyy HH:mm', { locale: es });
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center relative">
        <Button
          variant="outline"
          onClick={() => navigate('/configuracion/clientes-app')}
          className="flex items-center gap-2"
        >
          <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
          Volver a Clientes App
        </Button>
        <h1 className="text-3xl font-bold text-gray-900 absolute left-1/2 transform -translate-x-1/2">Gestión de Créditos</h1>
      </div>

      {/* Estadísticas */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <Card>
          <CardContent className="p-6">
            <div className="flex items-center">
              <div className="p-2 bg-blue-100 rounded-lg">
                <svg className="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                </svg>
              </div>
              <div className="ml-4">
                <p className="text-sm font-medium text-gray-600">Total Solicitudes</p>
                <p className="text-2xl font-bold text-gray-900">{estadisticas.total || 0}</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-6">
            <div className="flex items-center">
              <div className="p-2 bg-yellow-100 rounded-lg">
                <svg className="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                </svg>
              </div>
              <div className="ml-4">
                <p className="text-sm font-medium text-gray-600">Pendientes</p>
                <p className="text-2xl font-bold text-gray-900">{estadisticas.pendientes || 0}</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-6">
            <div className="flex items-center">
              <div className="p-2 bg-green-100 rounded-lg">
                <svg className="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                </svg>
              </div>
              <div className="ml-4">
                <p className="text-sm font-medium text-gray-600">Aprobados</p>
                <p className="text-2xl font-bold text-gray-900">{estadisticas.aprobados || 0}</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-6">
            <div className="flex items-center">
              <div className="p-2 bg-red-100 rounded-lg">
                <svg className="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </div>
              <div className="ml-4">
                <p className="text-sm font-medium text-gray-600">Rechazados</p>
                <p className="text-2xl font-bold text-gray-900">{estadisticas.rechazados || 0}</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="p-6">
            <div className="flex items-center">
              <div className="p-2 bg-blue-100 rounded-lg">
                <svg className="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1" />
                </svg>
              </div>
              <div className="ml-4">
                <p className="text-sm font-medium text-gray-600">Total Gastado</p>
                <p className="text-2xl font-bold text-gray-900">
                  ${totalGastado ? totalGastado.toLocaleString('es-CO') : '0'}
                </p>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Filtros */}
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center space-x-4">
            <Label htmlFor="filtro-estado">Filtrar por estado:</Label>
            <Select value={filtroEstado} onValueChange={setFiltroEstado}>
              <SelectTrigger className="w-48">
                <SelectValue placeholder="Seleccionar estado" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="todos">Todos</SelectItem>
                <SelectItem value="pendiente">Pendientes</SelectItem>
                <SelectItem value="aprobado">Aprobados</SelectItem>
                <SelectItem value="rechazado">Rechazados</SelectItem>
              </SelectContent>
            </Select>
          </div>
        </CardContent>
      </Card>

      {/* Lista de solicitudes */}
      <Card>
        <CardHeader>
          <CardTitle>Solicitudes de Crédito</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {solicitudes.length === 0 ? (
              <div className="text-center py-8 text-gray-500">
                No hay solicitudes de crédito
              </div>
            ) : (
              solicitudes.map((solicitud) => (
                <div key={solicitud.id} className="border rounded-lg p-4 hover:bg-gray-50">
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <div className="flex items-center space-x-3 mb-2">
                        <h3 className="font-semibold text-lg">{solicitud.nombre_completo}</h3>
                        {getEstadoBadge(solicitud.estado)}
                      </div>
                      
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm text-gray-600">
                        <div>
                          <p><strong>Cédula:</strong> {solicitud.cedula}</p>
                          <p><strong>Dependencia:</strong> {solicitud.dependencia}</p>
                        </div>
                        <div>
                          <p><strong>Teléfono:</strong> {solicitud.telefono}</p>
                          <p><strong>Fecha:</strong> {formatearFecha(solicitud.fecha_solicitud)}</p>
                        </div>
                      </div>

                      {solicitud.monto_aprobado && (
                        <div className="mt-2">
                          <p className="text-sm text-green-600">
                            <strong>Monto aprobado:</strong> ${solicitud.monto_aprobado.toLocaleString()}
                          </p>
                        </div>
                      )}

                      {solicitud.observaciones && (
                        <div className="mt-2">
                          <p className="text-sm text-gray-600">
                            <strong>Observaciones:</strong> {solicitud.observaciones}
                          </p>
                        </div>
                      )}
                    </div>

                    {solicitud.estado === 'pendiente' && (
                      <div className="flex space-x-2">
                        <Dialog>
                          <DialogTrigger asChild>
                            <Button
                              variant="outline"
                              size="sm"
                              onClick={() => setSolicitudSeleccionada(solicitud)}
                            >
                              Revisar
                            </Button>
                          </DialogTrigger>
                          <DialogContent className="max-w-md">
                            <DialogHeader>
                              <DialogTitle>Procesar Solicitud</DialogTitle>
                            </DialogHeader>
                            <div className="space-y-4">
                              <div>
                                <Label htmlFor="monto">Crédito ilimitado</Label>
                                <div style={{ 
                                  padding: '10px', 
                                  backgroundColor: '#e8f5e8', 
                                  border: '1px solid #28a745', 
                                  borderRadius: '4px',
                                  color: '#155724',
                                  fontSize: '14px'
                                }}>
                                  ✅ El usuario tendrá crédito ilimitado para realizar compras
                                </div>
                              </div>
                              <div>
                                <Label htmlFor="observaciones">Observaciones</Label>
                                <Textarea
                                  id="observaciones"
                                  value={observaciones}
                                  onChange={(e) => setObservaciones(e.target.value)}
                                  placeholder="Observaciones sobre la decisión"
                                  rows={3}
                                />
                              </div>
                              <div className="flex space-x-2">
                                <Button
                                  onClick={() => procesarSolicitud(solicitud, 'aprobado')}
                                  disabled={procesando || !montoAprobado}
                                  className="flex-1"
                                >
                                  Aprobar
                                </Button>
                                <Button
                                  variant="destructive"
                                  onClick={() => procesarSolicitud(solicitud, 'rechazado')}
                                  disabled={procesando}
                                  className="flex-1"
                                >
                                  Rechazar
                                </Button>
                              </div>
                            </div>
                          </DialogContent>
                        </Dialog>
                      </div>
                    )}
                  </div>
                </div>
              ))
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  );
};

export default GestionCreditos;
