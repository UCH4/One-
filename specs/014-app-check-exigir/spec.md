# Spec 014: Exigir App Check (antibots)

**Estado**: borrador · 2026-12-29

## Problema
Cualquiera con las claves públicas de Firebase puede llamar a Firestore desde un script. App Check comprueba que el pedido viene de la app real (Play Integrity en Android).

## Requisitos
- FR1 Registrar la app de Android en Firebase → App Check con Play Integrity (lo hace Ucha en la consola; yo dejo los pasos).
- FR2 Mirar la métrica de pedidos verificados al menos 7 días; exigir solo cuando más del 95 % venga verificado.
- FR3 iPhone queda sin exigir hasta tener cuenta paga de Apple (App Attest). Mientras tanto, NO se puede exigir en Firestore sin romper el iPhone → decidir: exigir solo cuando haya App Attest, o usar token de depuración en el iPhone de Ucha.
- FR4 El servidor de avisos no se afecta (usa cuenta de servicio).

## Decisión pendiente para Ucha
¿Esperamos a Apple (recomendado) o exigimos ya con token de depuración en tu iPhone?
