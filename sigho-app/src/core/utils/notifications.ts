import * as Device from 'expo-device';
import { Platform } from 'react-native';

// Evitamos cargar expo-notifications en Web porque genera advertencias en consola
const Notifications = Platform.OS !== 'web' ? require('expo-notifications') : null;

export const CANAL_NOTIFICACIONES_SOPORTE = 'alertas_soporte_v2';
export const SONIDO_NOTIFICACIONES_SOPORTE = 'soporte.mp3';

// Esto le dice a la app qué hacer si recibe una notificación MIENTRAS el usuario la está usando (solo móvil)
if (Platform.OS !== 'web' && Notifications) {
    Notifications.setNotificationHandler({
        handleNotification: async (notification: any) => {
            return {
                shouldShowAlert: true,
                shouldPlaySound: true,
                shouldSetBadge: false,
                shouldShowBanner: true,
                shouldShowList: true,
            };
        },
    });
}

export async function registrarParaNotificacionesPush(): Promise<string | undefined> {
    if (Platform.OS === 'web') {
        console.log('Notificaciones Push omitidas en entorno web.');
        return undefined;
    }
    // -------------------------------

    let token;

    if (Platform.OS === 'android') {
        // Canal dedicado con tono personalizado soporte.mp3 (Android no cambia sonido de canales previos)
        await Notifications.setNotificationChannelAsync(CANAL_NOTIFICACIONES_SOPORTE, {
            name: 'Alertas Soporte SSU',
            importance: Notifications.AndroidImportance.MAX,
            vibrationPattern: [0, 250, 250, 250],
            lightColor: '#173D70',
            sound: SONIDO_NOTIFICACIONES_SOPORTE,
        });
        await Notifications.setNotificationChannelAsync('default', {
            name: 'Alertas SigHov2',
            importance: Notifications.AndroidImportance.MAX,
            vibrationPattern: [0, 250, 250, 250],
            lightColor: '#173D70',
            sound: SONIDO_NOTIFICACIONES_SOPORTE,
        });
    }

    // Comprobamos que sea un celular físico (los emuladores web no siempre soportan push)
    if (Device.isDevice) {
        const { status: existingStatus } = await Notifications.getPermissionsAsync();
        let finalStatus = existingStatus;

        // Si no tiene permiso, se lo pedimos al usuario (en iOS solicitamos alerta, sonido y badge explícitamente)
        if (existingStatus !== 'granted') {
            const { status } = await Notifications.requestPermissionsAsync(
                Platform.OS === 'ios'
                    ? {
                        ios: {
                            allowAlert: true,
                            allowBadge: true,
                            allowSound: true,
                        },
                    }
                    : undefined
            );
            finalStatus = status;
        }

        if (finalStatus !== 'granted') {
            console.log('Permiso denegado para notificaciones push.');
            return undefined;
        }

        let timeoutId: ReturnType<typeof setTimeout> | null = null;
        try {
            // IMPORTANTE: Usamos getDevicePushTokenAsync() para obtener el token puro de Firebase (FCM)
            // porque tu backend usa firebase-admin, NO el servidor intermediario de Expo.
            // Timeout de 4s para no colgar la app si no hay salida a internet (solo red LAN).
            const timeoutPromise = new Promise<never>((_, reject) => {
                timeoutId = setTimeout(() => reject(new Error('Timeout obteniendo token FCM (sin internet).')), 4000);
            });
            const pushTokenData: any = await Promise.race([
                Notifications.getDevicePushTokenAsync(),
                timeoutPromise,
            ]);
            token = pushTokenData?.data;
            console.log('Token FCM generado:', token);
        } catch (error) {
            console.warn('No se pudo generar token FCM (posiblemente sin salida a internet):', error);
        } finally {
            if (timeoutId) clearTimeout(timeoutId);
        }
    } else {
        console.log('Estás en un emulador o web. Usa un dispositivo físico para Push.');
    }

    return token;
}

/** Escucha la apertura de avisos de asignación, incluso al iniciar la app desde una notificación. */
export function escucharAperturaNotificacion(callback: (datos: Record<string, unknown>) => void) {
    if (Platform.OS === 'web' || !Notifications) return () => {};

    let ultimaRespuesta = '';
    const procesarRespuesta = (respuesta: any) => {
        if (!respuesta) return;
        const datos = respuesta.notification?.request?.content?.data;
        if (!datos || !datos.idSolicitud) return;
        const clave = `${respuesta.notification.request.identifier}:${respuesta.actionIdentifier}`;
        if (clave === ultimaRespuesta) return;
        ultimaRespuesta = clave;
        callback(datos);
        Notifications.clearLastNotificationResponseAsync?.().catch(() => {});
    };

    const suscripcion = Notifications.addNotificationResponseReceivedListener(procesarRespuesta);
    Notifications.getLastNotificationResponseAsync?.().then(procesarRespuesta).catch(() => {});
    return () => suscripcion.remove();
}

/** Permite mostrar dentro de la app los avisos que llegan mientras está abierta, en cualquier rol. */
export function escucharNotificacionRecibida(callback: (notificacion: { titulo: string; cuerpo: string; datos: Record<string, unknown> }) => void) {
    if (Platform.OS === 'web' || !Notifications) return () => {};

    const suscripcion = Notifications.addNotificationReceivedListener((notificacion: any) => {
        const contenido = notificacion.request?.content;
        callback({
            titulo: String(contenido?.title || 'Nueva notificación'),
            cuerpo: String(contenido?.body || ''),
            datos: contenido?.data || {},
        });
    });
    return () => suscripcion.remove();
}

export const registrarCanalNotificaciones = async () => {
    if (Platform.OS === 'android') {
        try {
            await Notifications.setNotificationChannelAsync(CANAL_NOTIFICACIONES_SOPORTE, {
                name: 'Alertas Soporte SSU',
                importance: Notifications.AndroidImportance.MAX,
                vibrationPattern: [0, 250, 250, 250],
                lightColor: '#173D70',
                sound: SONIDO_NOTIFICACIONES_SOPORTE,
            });
            await Notifications.setNotificationChannelAsync('default', {
                name: 'default',
                importance: Notifications.AndroidImportance.MAX,
                vibrationPattern: [0, 250, 250, 250],
                lightColor: '#173D70',
                sound: SONIDO_NOTIFICACIONES_SOPORTE,
            });
        } catch (error) {
            // Silenciamos el error en Expo Go para que no bloquee la app
            console.warn("No se pudo configurar el canal de notificaciones en este entorno:", error);
        }
    }
};

/**
 * Dispara una notificación emergente tipo WhatsApp en el celular (Android/iOS)
 * o una notificación de escritorio en el navegador Web cuando llega una insistencia.
 */
export const dispararAlertaInsistenciaDispositivo = async (titulo: string, cuerpo: string) => {
    try {
        if (Platform.OS === 'web') {
            if (typeof window !== 'undefined' && 'Notification' in window) {
                if (window.Notification.permission === 'granted') {
                    new window.Notification(titulo, { body: cuerpo });
                } else if (window.Notification.permission !== 'denied') {
                    const perm = await window.Notification.requestPermission();
                    if (perm === 'granted') {
                        new window.Notification(titulo, { body: cuerpo });
                    }
                }
            }
            return;
        }

        if (Notifications) {
            await Notifications.scheduleNotificationAsync({
                content: {
                    title: titulo,
                    body: cuerpo,
                    sound: SONIDO_NOTIFICACIONES_SOPORTE,
                    priority: Notifications.AndroidNotificationPriority?.MAX,
                },
                trigger: null, // Inmediata
            });
        }
    } catch (e) {
        console.log('Aviso mostrando notificación local:', e);
    }
};
