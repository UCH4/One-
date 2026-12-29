# Spec 012: Invitar al grupo por link

**Estado**: hecha (falta publicar reglas y servidor) · 2026-12-29

## Problema
Para pasar un grupo de WhatsApp a One había que agregar a cada uno como amigo y después invitarlo. Es la mejor forma de que llegue gente nueva y era mucho trabajo.

## Historias
1. (P1) Como dueño del grupo, toco "Crear el link" y "Compartir el link", y lo mando al WhatsApp.
2. (P1) Como integrante, toco el link: con la app, entro solo al grupo y se abre; sin la app, la página explica cómo bajarla.

## Requisitos
- FR1 Código de 10 letras y números al azar; solo el dueño lo crea (reglas).
- FR2 Para entrar hay que tener cuenta; el servidor suma a la persona con el nombre de su perfil y la saca de invitados.
- FR3 Máximo 40 personas. Si el dueño bloqueó a alguien, no entra.
- FR4 La página del link muestra solo el nombre del grupo.
- FR5 Como mucho 20 intentos por hora por persona.

## Decisiones
Entrar lo hace el servidor (cuenta de servicio), no la app: las reglas no se aflojan y el código no se adivina listando grupos.
