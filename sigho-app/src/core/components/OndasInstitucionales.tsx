import React from 'react';
import { Platform, StyleSheet, View, useWindowDimensions } from 'react-native';

interface OndaSuperiorProps {
    height?: number;
    backgroundColor?: string;
    style?: any;
}

/**
 * Curva institucional SSU (Rojo predominante + acento Azul Real + transición al fondo blanco/gris claro).
 * Usa arcos elípticos proporcionales al ancho de pantalla para evitar cortes en Android e iOS.
 */
export const OndaSuperiorSSU = ({
    height = 22,
    backgroundColor = '#F5F7FA',
    style,
}: OndaSuperiorProps) => {
    const { width } = useWindowDimensions();

    if (Platform.OS === 'web') {
        return (
            <View style={[styles.topWrapper, { height }, style]} pointerEvents="none">
                <svg
                    viewBox="0 0 1440 120"
                    preserveAspectRatio="none"
                    style={{ width: '100%', height: '100%', display: 'block' }}
                >
                    <rect x="0" y="0" width="1440" height="120" fill={backgroundColor} />
                    {/* Onda azul delgada de izquierda a derecha */}
                    <path
                        d="M0,0 L1440,0 L1440,86 C1220,118 980,46 720,78 C460,110 220,42 0,74 Z"
                        fill="#083685"
                    />
                    {/* Onda roja predominante superpuesta, dejando una cinta azul delgada y fluida */}
                    <path
                        d="M0,0 L1440,0 L1440,62 C1220,94 980,22 720,54 C460,86 220,18 0,50 Z"
                        fill="#C8081E"
                    />
                </svg>
            </View>
        );
    }

    // En móvil: onda delgada y suave de izquierda a derecha con cinta azul fina
    const radioBase = Math.max(width * 2.4, 820);

    return (
        <View style={[styles.topWrapper, { height, backgroundColor }, style]} pointerEvents="none">
            {/* Cinta azul real delgada */}
            <View
                style={{
                    position: 'absolute',
                    width: radioBase,
                    height: radioBase,
                    borderRadius: radioBase / 2,
                    backgroundColor: '#083685',
                    bottom: 2,
                    left: -radioBase * 0.16,
                }}
            />
            {/* Capa roja predominante superpuesta dejando solo una onda azul delgada */}
            <View
                style={{
                    position: 'absolute',
                    width: radioBase,
                    height: radioBase,
                    borderRadius: radioBase / 2,
                    backgroundColor: '#C8081E',
                    bottom: 7,
                    left: -radioBase * 0.24,
                }}
            />
        </View>
    );
};

interface OndaInferiorProps {
    height?: number;
    style?: any;
}

/**
 * Curva decorativa inferior SSU (Rojo predominante + Azul Real) elevándose suavemente hacia la derecha,
 * diseñada para quedar detrás de la barra inferior blanca redondeada.
 */
export const OndaInferiorSSU = ({ height = 56, style }: OndaInferiorProps) => {
    const { width } = useWindowDimensions();

    if (Platform.OS === 'web') {
        return (
            <View style={[styles.bottomWrapper, { height }, style]} pointerEvents="none">
                <svg
                    viewBox="0 0 1440 160"
                    preserveAspectRatio="none"
                    style={{ width: '100%', height: '100%', display: 'block' }}
                >
                    <path
                        d="M0,160 L1440,160 L1440,14 C1160,68 820,108 420,126 C220,135 90,144 0,152 Z"
                        fill="#D4001A"
                    />
                    <path
                        d="M260,160 L1440,160 L1440,52 C1180,100 880,124 540,138 C420,144 330,152 260,160 Z"
                        fill="#083685"
                    />
                </svg>
            </View>
        );
    }

    const anchoBanda = Math.max(width * 1.35, 500);

    return (
        <View style={[styles.bottomWrapper, { height }, style]} pointerEvents="none">
            {/* Cinta roja elevándose suavemente de izquierda a derecha */}
            <View
                style={{
                    position: 'absolute',
                    width: anchoBanda,
                    height: height * 2.1,
                    backgroundColor: '#D4001A',
                    borderTopLeftRadius: anchoBanda * 0.6,
                    bottom: -height * 1.15,
                    right: -width * 0.12,
                    transform: [{ rotate: '-5.5deg' }],
                }}
            />
            {/* Cinta azul real debajo de la roja en la esquina derecha */}
            <View
                style={{
                    position: 'absolute',
                    width: anchoBanda,
                    height: height * 1.9,
                    backgroundColor: '#083685',
                    borderTopLeftRadius: anchoBanda * 0.55,
                    bottom: -height * 1.28,
                    right: -width * 0.18,
                    transform: [{ rotate: '-4.2deg' }],
                }}
            />
        </View>
    );
};

const styles = StyleSheet.create({
    topWrapper: {
        width: '100%',
        overflow: 'hidden',
    },
    bottomWrapper: {
        width: '100%',
        overflow: 'hidden',
        position: 'relative',
    },
});
