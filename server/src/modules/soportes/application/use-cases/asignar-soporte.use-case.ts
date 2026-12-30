import { Injectable, Inject } from '@nestjs/common';
import { SoporteRepositoryPort } from '../../domain/ports/soporte.repository.port';
import { NotificationServicePort } from '../../domain/ports/notification.service.port';
import { AsignarSoporteDto } from '../dtos/asignar-soporte.dto';

@Injectable()
export class AsignarSoporteUseCase {
  constructor(
    @Inject('SoporteRepositoryPort')
    private readonly soporteRepository: SoporteRepositoryPort,
    
    @Inject('NotificationServicePort')
    private readonly notificationService: NotificationServicePort,
  ) {}

  async ejecutar(idOperador: number, dto: AsignarSoporteDto) {
    const asignacion = await this.soporteRepository.asignarSoporteTransaccional(idOperador, dto);
    const idSoporte = Number(dto.idTecnico ?? dto.id_soporte);

    const codigo = asignacion.codigoTicket || `#${asignacion.idSolicitud ?? dto.idSolicitud}`;

    if (idSoporte) {
      void this.notificationService
        .enviarNotificacion(
          idSoporte,
          'Nuevo Ticket Asignado',
          `Te asignaron el ticket ${codigo}. Cambia al modo TÉCNICO para atenderlo.`,
          {
            idAsignacion: String(asignacion.idAsignacion ?? asignacion.id ?? ''),
            idSolicitud: String(asignacion.idSolicitud ?? dto.idSolicitud ?? ''),
            codigoTicket: String(asignacion.codigoTicket ?? ''),
            rolDestino: 'TECNICO',
            tipoNotificacion: 'ASIGNACION_TECNICO',
          }
        )
        .catch((error) => {
          console.warn('Asignación exitosa, pero falló la notificación al técnico en segundo plano:', error);
        });
    }

    if (asignacion?.idUsuario && !asignacion?.esManual && Number(asignacion.idUsuario) !== idSoporte) {
      void this.notificationService
        .enviarNotificacion(
          Number(asignacion.idUsuario),
          'Ticket Asignado',
          `Tu solicitud ${codigo} ya fue asignada a un técnico de soporte.`,
          {
            idAsignacion: String(asignacion.idAsignacion ?? asignacion.id ?? ''),
            idSolicitud: String(asignacion.idSolicitud ?? dto.idSolicitud ?? ''),
            codigoTicket: String(asignacion.codigoTicket ?? ''),
            rolDestino: 'USUARIO',
            tipoNotificacion: 'ASIGNACION_USUARIO',
          }
        )
        .catch((error) => {
          console.warn('Asignación exitosa, pero falló la notificación al usuario en segundo plano:', error);
        });
    }

    return {
      exito: true,
      mensaje: 'Ticket asignado exitosamente al técnico.',
      datos: asignacion,
    };
  }
}
