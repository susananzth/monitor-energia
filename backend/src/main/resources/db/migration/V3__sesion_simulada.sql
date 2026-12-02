-- Las sesiones de demostración se marcan para no confundirlas nunca con mediciones reales.
ALTER TABLE sesion_medicion ADD COLUMN simulada BOOLEAN NOT NULL DEFAULT FALSE;
