export const theme = {
    colors: {
        // Paleta institucional SSU La Paz: azul marino en navegación + rojo vino en acciones.
        // Mantener ambos tonos separados evita que las pantallas internas parezcan una pantalla de alerta.
        headerBg: '#173D70', // Azul institucional para cabeceras y barra de estado
        primary: '#173D70', // Azul institucional para íconos, botones y navegación
        primaryDark: '#102D55', // Variante oscura para acentos y ondas
        primarySoft: '#EAF1FA', // Azul muy claro para fondos secundarios e informativos
        activeRed: '#B8324B', // Rojo vino para pendientes, filtros y selección activa
        activeRedDark: '#8F2338', // Variante profunda para estado presionado
        accentRed: '#B8324B', // Alias rojo vino institucional
        accentRedSoft: '#FEE2E2', // Fondo suave para badges de prioridad ALTA/URGENTE
        secondaryBlue: '#173D70', // Azul institucional SSU
        secondaryBlueDark: '#102D55', // Azul marino SSU de apoyo
        secondarySky: '#29ABE2', // Celeste acero de apoyo (armonía con SigHov2)
        surfaceSoft: '#EAF1FA', // Fondo azul muy suave para botones secundarios (Huella / Face ID)
        secondary: '#173D70', // Azul institucional
        success: '#1D6F42', // Verde para Exportar Excel y estado Finalizada
        background: '#EAF1FA', // Azul muy claro para el fondo general
        surface: '#FFFFFF', // Blanco puro para tarjetas y formularios

        // Textos
        textPrimary: '#25364D', // Gris azulado para títulos y lectura principal
        textSecondary: '#52647A', // Variante suave para subtítulos y fechas
        textLight: '#FFFFFF', // Texto blanco sobre fondos oscuros/azules/rojos

        // Estados (Etiquetas de tickets de soporte)
        danger: '#C81D25', // Rojo Carmesí SSU para alertas y alta prioridad
        warning: '#F39C12', // Naranja para En Proceso / prioridad media
        info: '#173D70', // Azul institucional para estados informativos

        // Bordes
        border: '#E2E8F0',
    },
    spacing: {
        xs: 4,
        sm: 8,
        md: 16,
        lg: 24,
        xl: 32,
    },
    borderRadius: {
        sm: 4,
        md: 8, // Bordes redondeados estándar de las tarjetas en la imagen
        lg: 16,
        pill: 9999, // Para botones completamente redondeados como el de "Nueva Cita"
    },
    typography: {
        sizes: {
            sm: 12,
            md: 14,
            lg: 16,
            xl: 20,
            title: 24,
        },
        weights: {
            regular: '400' as const,
            medium: '500' as const,
            bold: '700' as const,
        }
    },
    shadows: {
        // Sombra suave para que las tarjetas blancas resalten sobre el fondo gris
        card: {
            shadowColor: '#000',
            shadowOffset: { width: 0, height: 2 },
            shadowOpacity: 0.1,
            shadowRadius: 4,
            elevation: 3, // Para Android
        }
    }
};
