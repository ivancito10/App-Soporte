import { Injectable, BadRequestException, Inject } from '@nestjs/common';
import { SoporteRepositoryPort } from '../../domain/ports/soporte.repository.port';
import { ReasignarSoporteDto } from '../dtos/reasignar-soporte.dto';
import { NotificationServicePort } from '../../domain/ports/notification.service.port';


@Injectable()
export class ReasignarSoporteUseCase {
  constructor(
    @Inject('SoporteRepositoryPort')
    private readonly soporteRepo: SoporteRepositoryPort, // <-- Cambiado aquí también
    @Inject('NotificationServicePort')
    private readonly notificationService: NotificationServicePort,
  ) {}

  async ejecutar(idAsignacion: number, idDeSoporte: number, dto: ReasignarSoporteDto) {
    if (!idDeSoporte) {
      throw new BadRequestException('Técnico actual no identificado.');
    }
    
    if (Number(idDeSoporte) === Number(dto.id_a_soporte)) {
      throw new BadRequestException('No puedes reasignarte la tarea a ti mismo.');
    }
    
    const resultado = await this.soporteRepo.reasignarSoporteTransaccional(idAsignacion, idDeSoporte, dto, 'TECNICO');

    const idNuevoTecnico = Number(dto.id_a_soporte);
    const codigo = resultado.codigoTicket || `#${resultado.idSolicitud}`;

    void (async () => {
      try {
        // 1. Notificar al nuevo técnico asignado (NO al técnico saliente idDeSoporte)
        if (idNuevoTecnico > 0) {
          await this.notificationService.enviarNotificacion(
            idNuevoTecnico,
            'Soporte derivado',
            `Te derivaron el ticket ${codigo}. Cambia al modo TÉCNICO para atenderlo.`,
            {
              idAsignacion: String(resultado.idAsignacion ?? ''),
              idSolicitud: String(resultado.idSolicitud ?? ''),
              codigoTicket: String(resultado.codigoTicket ?? ''),
              rolDestino: 'TECNICO',
              tipoNotificacion: 'ASIGNACION_TECNICO',
            },
          );
        }

        // 2. Notificar a los OPERADOR activos (sin duplicar si el nuevo técnico también es operador, y excluyendo al técnico saliente si no es operador)
        const idsOperadores = await this.soporteRepo.obtenerIdsOperadoresActivos();
        const operadoresDestino = Array.from(
          new Set(idsOperadores.filter((id) => id > 0 && id !== idNuevoTecnico && id !== Number(idDeSoporte))),
        );
        if (operadoresDestino.length > 0) {
          await this.notificationService.enviarNotificacion(
            operadoresDestino,
            'Ticket Derivado / Reasignado',
            `El ticket ${codigo} fue derivado a un nuevo técnico.`,
            {
              idAsignacion: String(resultado.idAsignacion ?? ''),
              idSolicitud: String(resultado.idSolicitud ?? ''),
              codigoTicket: String(resultado.codigoTicket ?? ''),
              rolDestino: 'OPERADOR',
              tipoNotificacion: 'REASIGNACION_OPERADOR',
            },
          );
        }
      } catch (error) {
        console.warn('Derivación completada, pero falló la notificación en segundo plano:', error);
      }
    })();

    return {
      exito: true,
      mensaje: 'El soporte ha sido reasignado correctamente.',
      datos: resultado,
    };
  }
}
