# Montaje del prototipo

Guía para armar el monitor con un ESP32 DevKit y un sensor SCT-013-000 (100 A : 50 mA). La calibración está en [calibracion.md](calibracion.md).

> ⚠️ El circuito del ESP32 trabaja con 3,3 V. Lo único que va a 220 V es el **cable separador de línea** (paso 6): se arma con todo desenchufado y lo revisa una persona con experiencia antes de usarlo. Nunca abras el cable de un electrodoméstico.

## Materiales

| Componente | Cantidad | Uso |
|---|---|---|
| ESP32 DevKit V1 (30 o 38 pines) | 1 | ADC, cálculo de Irms y Wi-Fi |
| SCT-013-000 100 A : 50 mA | 1 | Transformador de corriente de núcleo partido |
| Resistencia 47 Ω (o 75 Ω) | 1 | Carga Rb |
| Resistencias 15 kΩ y 10 kΩ | 1 y 1 | Divisor: nivel de continua ≈ 1,32 V |
| Resistencia 1 kΩ + condensador 100 nF | 1 y 1 | Filtro RC (τ = 100 µs) |
| Condensador electrolítico 10 µF | 1 | Desacople del punto medio |
| Jack 3,5 mm hembra para PCB, placa perforada y bornera de 2 polos | 1 | Conexión del sensor |
| Protoboard, cables dupont (M-M y M-H), cable USB de datos | — | Montaje y programación |
| Multímetro | 1 | Comprobaciones antes de conectar |
| Pinza amperimétrica AC | 1 | Referencia para calibrar |
| Enchufe, tomacorriente y ~1,5 m de cable de 2 o 3 hilos | 1 | Cable separador de línea |

Código de colores (4 bandas): 47 Ω amarillo-violeta-negro · 75 Ω violeta-verde-negro · 1 kΩ marrón-negro-rojo · 10 kΩ marrón-negro-naranja · 15 kΩ marrón-verde-naranja. Las de 1 % tienen 5 bandas: confirmar con el multímetro. En el electrolítico, la franja marca la pata negativa (la más corta).

## Paso 1 · ESP32 solo

1. En la web, registrar el dispositivo y anotar su `id` y su `api_key` (se muestra una sola vez).
2. `cp include/secrets.example.h include/secrets.h` y completar Wi-Fi (**2,4 GHz**), `API_BASE_URL`, `DEVICE_ID` y `DEVICE_API_KEY`.
3. En WSL2, compartir el USB desde PowerShell (administrador):
   ```
   winget install usbipd
   usbipd list
   usbipd bind --busid <X-Y>
   usbipd attach --wsl --busid <X-Y>
   ```
4. Compilar, subir y abrir el monitor serial:
   ```bash
   cd firmware
   pio run -e esp32dev -t upload -t monitor
   ```
   Si se queda en `Connecting....`, mantener presionado **BOOT** hasta que empiece a subir.
5. Resultado esperado: conecta al Wi-Fi y envía lecturas (sin sensor, los valores no tienen sentido).

## Paso 2 · Módulo del jack (soldado)

La resistencia de carga va soldada al jack para que el secundario del TC nunca quede abierto por un cable suelto.

1. Soldar el jack en la placa perforada.
2. Con el plug del sensor puesto y el multímetro en continuidad, ubicar la pata de la **punta (tip)** y la de la **manga (sleeve)**. El anillo del medio no se usa.
3. Soldar **Rb entre tip y sleeve**, lo más cerca posible del jack.
4. Soldar una bornera de 2 polos (tip y sleeve) y marcar cuál es cuál.
5. Comprobar sin el sensor: entre tip y sleeve se mide ≈ 47 Ω.

## Paso 3 · Divisor y filtro en la protoboard

```
  ESP32 3V3 ──[15 kΩ]──┬──[10 kΩ]── GND
                       │
                     MEDIO (≈1,32 V) ──(+)[10 µF](−)── GND
                       │
                   SLEEVE (bornera)
                       ┆  Rb 47 Ω (soldada en el módulo)
                     TIP (bornera)
                       │
                    [1 kΩ]
                       │
  ESP32 GPIO34 ────────┴──[100 nF]── GND
```

1. Alimentar las filas de la protoboard con **3V3** y **GND** del ESP32 (no usar 5V/VIN).
2. Armar el divisor y el 10 µF.
3. **Medir antes de seguir:** entre MEDIO y GND, ≈ 1,32 V.
4. Conectar SLEEVE → MEDIO y TIP → 1 kΩ → GPIO34, con el 100 nF entre GPIO34 y GND.

Solo se usan pines de ADC1 (GPIO32–39): el ADC2 no funciona con el Wi-Fi activo. Con 1,32 V de continua y Rb = 47 Ω, la señal se mantiene dentro del rango confiable del ADC (150–2450 mV) hasta ≈ 34 A rms.

## Paso 4 · Prueba sin corriente

Con el sensor conectado al jack y sin abrazar nada, el monitor serial debe mostrar Irms ≈ 0 y ningún aviso `[adc] … fuera de 150–2450 mV`. Si aparece, revisar el divisor.

## Paso 5 · Cable separador de línea

Una extensión corta en la que fase y neutro quedan separados en un tramo, para que el TC abrace un solo conductor.

1. Armar una extensión normal: enchufe en un extremo y tomacorriente en el otro, cada hilo al mismo terminal en ambos lados.
2. En el medio, retirar **solo la cubierta exterior** en 10–15 cm, sin dañar el aislamiento de cada hilo. Asegurar los bordes con cinta.
3. Verificar que los tornillos del tomacorriente no queden expuestos.
4. Con el multímetro y **sin enchufar**: continuidad de cada hilo de punta a punta y **ninguna continuidad entre hilos distintos**.
5. Hacerlo revisar antes del primer uso.

## Paso 6 · Primera medición

- **Conectar:** sensor al jack → abrazar **un solo hilo** del tramo separado → enchufar el separador → encender la carga.
- **Desconectar:** en orden inverso. No retirar el plug del jack mientras el TC abraza un conductor con corriente.

Si el TC abraza los dos hilos, la lectura es ≈ 0: las corrientes de ida y vuelta se cancelan (ley de Ampère).

### Qué carga usar

| Carga | Sirve para | Nota |
|---|---|---|
| Secadora de cabello, plancha, hervidor, foco incandescente | Calibrar | Resistivas: FP ≈ 1, como supone el proyecto |
| Cargador de laptop o celular | Solo ver que responde | Corriente baja (< 0,5 A), con picos y FP ≈ 0,5–0,6: la Irms es válida, pero P_est sale inflada |

Para corrientes bajas, dar **N vueltas** del hilo por la ventana del TC y poner `N_VUELTAS = N` en `include/config.h`: la señal se multiplica por N y el firmware divide la lectura entre N.
