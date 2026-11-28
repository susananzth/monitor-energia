# Calibración

Compara la corriente eficaz del prototipo con una pinza amperimétrica de referencia y ajusta `K_CAL` en `firmware/include/config.h`. Meta: diferencia ≤ 5 % en 3 niveles de corriente.

## Antes de empezar

- Montaje terminado y probado ([montaje.md](montaje.md)).
- Carga resistiva con varios niveles: secadora de cabello, plancha (mínimo y máximo), hervidor o foco incandescente.
- `K_CAL = 1.0` y `N_VUELTAS = 1.0` en `config.h`.

## Procedimiento

1. Conectar la carga al cable separador. El TC del prototipo y la pinza abrazan **el mismo hilo**.
2. Esperar unos 30 s con la carga estable.
3. Anotar la Irms de la pinza y la del prototipo (monitor serial o web). Repetir 3 veces por nivel.
4. Repetir con 3 niveles de corriente distintos (por ejemplo ~0,5 A, ~2 A y ~5 A).
5. Calcular, por nivel:

   ```
   K_i = I_pinza / I_prototipo
   ```

   y tomar `K_CAL` como el promedio de los K_i.
6. Poner ese valor en `config.h`, volver a subir el firmware y repetir las mediciones.

## Registro

| Nivel | Carga | I_pinza (A) | I_prototipo (A) | Diferencia (A) | Diferencia (%) |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

```
Diferencia (A) = |I_prototipo − I_pinza|
Diferencia (%) = Diferencia (A) / I_pinza · 100
```

## Si no se alcanza la meta

- **Error alto solo con corrientes bajas:** la señal está cerca del ruido. Usar `N_VUELTAS` (varias vueltas del hilo por el TC) o cambiar Rb a 75 Ω (actualizar `R_B_OHM`).
- **Avisos `[adc] … fuera de 150–2450 mV`:** la señal se recorta. Revisar el divisor (≈ 1,32 V) o bajar Rb.
- **Lectura distinta de 0 sin carga:** subir `I_MIN_A`.
- **K_i muy distintos entre niveles:** revisar las soldaduras del jack y que la pinza mida en el rango adecuado (resolución de 0,01 A).
