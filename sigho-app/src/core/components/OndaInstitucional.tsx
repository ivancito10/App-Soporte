import React from 'react';
import { Image, Platform, StyleSheet, View, useWindowDimensions } from 'react-native';

const ONDA_AZUL_ARRIBA = require('../../../assets/onda-azul-arriba.png');
const ONDA_AZUL_ABAJO = require('../../../assets/onda-azul-abajo.png');
const ONDA_LOGIN_ARRIBA = require('../../../assets/onda-login-arriba.png');
const ONDA_LOGIN_ABAJO = require('../../../assets/onda-login-abajo.png');

export interface OndaInstitucionalProps {
    posicion: 'arriba' | 'abajo';
    variante?: 'azul' | 'tricolor';
    color?: string;
    style?: any;
}

/**
 * Onda decorativa institucional de borde a borde, 100% responsive para celulares (5"-6.5"),
 * tablets (7"-12") y Web, sin librerías nativas nuevas.
 * - variante="azul" (por defecto): onda puramente azul institucional (#173D70) para pantallas internas.
 * - variante="tricolor": onda doble capa rojo (#B8324B) + azul marino (#102D55) para LoginScreen.
 */
export const OndaInstitucional = ({
    posicion,
    variante = 'azul',
    color = '#173D70',
    style,
}: OndaInstitucionalProps) => {
    const { width } = useWindowDimensions();

    const esTricolor = variante === 'tricolor';
    const alturaBase = width < 480 ? 20 : width < 900 ? 26 : 30;
    const altura = esTricolor ? alturaBase + 8 : alturaBase;

    const imagenMovil = esTricolor
        ? posicion === 'arriba'
            ? ONDA_LOGIN_ARRIBA
            : ONDA_LOGIN_ABAJO
        : posicion === 'arriba'
            ? ONDA_AZUL_ARRIBA
            : ONDA_AZUL_ABAJO;

    const renderSvgWeb = () => {
        if (esTricolor) {
            return posicion === 'arriba' ? (
                <svg
                    width="100%"
                    height={altura}
                    viewBox="0 0 1440 120"
                    preserveAspectRatio="none"
                    style={{ display: 'block', width: '100%', height: '100%' }}
                >
                    <path
                        d="M0,0 L1440,0 L1440,92 C1180,122 920,44 680,82 C440,118 220,46 0,80 Z"
                        fill="#173D70"
                    />
                    <path
                        d="M0,0 L1440,0 L1440,60 C1180,104 920,16 680,56 C440,96 220,22 0,58 Z"
                        fill="#B8324B"
                    />
                </svg>
            ) : (
                <svg
                    width="100%"
                    height={altura}
                    viewBox="0 0 1440 120"
                    preserveAspectRatio="none"
                    style={{ display: 'block', width: '100%', height: '100%' }}
                >
                    <path
                        d="M0,120 L1440,120 L1440,30 C1180,6 920,84 680,44 C440,8 220,82 0,46 Z"
                        fill="#B8324B"
                    />
                    <path
                        d="M0,120 L1440,120 L1440,62 C1180,30 920,102 680,72 C440,44 220,104 0,76 Z"
                        fill="#173D70"
                    />
                </svg>
            );
        }

        const pathD =
            posicion === 'arriba'
                ? 'M0,0 L1440,0 L1440,68 C1200,114 960,18 720,64 C480,110 240,18 0,68 Z'
                : 'M0,120 L1440,120 L1440,52 C1200,6 960,102 720,56 C480,10 240,102 0,52 Z';

        return (
            <svg
                width="100%"
                height={altura}
                viewBox="0 0 1440 120"
                preserveAspectRatio="none"
                style={{ display: 'block', width: '100%', height: '100%' }}
            >
                <path d={pathD} fill={color} />
            </svg>
        );
    };

    return (
        <View
            pointerEvents="none"
            style={[
                styles.wrapper,
                { height: altura },
                posicion === 'arriba' && styles.topFlush,
                style,
            ]}
        >
            {Platform.OS === 'web' ? (
                renderSvgWeb()
            ) : (
                <Image
                    source={imagenMovil}
                    style={{ width: '100%', height: altura }}
                    resizeMode="stretch"
                />
            )}
        </View>
    );
};

const styles = StyleSheet.create({
    wrapper: {
        width: '100%',
        overflow: 'hidden',
    },
    topFlush: {
        marginTop: -1,
    },
});
