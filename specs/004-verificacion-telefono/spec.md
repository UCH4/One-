# Feature Specification: Perfil verificado por teléfono

**Feature Branch**: `004-verificacion-telefono`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Insignia de perfil verificado al confirmar el número de teléfono, para bajar perfiles truchos y bots."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Verificar mi teléfono (Priority: P1)

En mi perfil toco "Verificar perfil", pongo mi número de celular, me llega un código por SMS, lo
escribo y mi perfil queda con la insignia "Verificado" ✓ junto al nombre.

**Why this priority**: es la función entera; da confianza para aceptar desconocidos.

**Independent Test**: verifico una cuenta con un número real; la insignia aparece en mi perfil, en
mi carta y donde aparece mi nombre en pedidos.

**Acceptance Scenarios**:

1. **Given** pongo un número y el código correcto, **When** confirmo, **Then** mi perfil queda
   verificado.
2. **Given** pongo un código incorrecto 5 veces, **When** sigo intentando, **Then** se bloquea por 1
   hora.
3. **Given** ese número ya verificó otra cuenta, **When** intento usarlo, **Then** se rechaza: un
   número, una cuenta.

---

### User Story 2 - Ver quién está verificado (Priority: P1)

Como organizador, cuando alguien pide entrar a mi partido veo si está verificado. Puedo filtrar para
aceptar solo verificados en partidos que crea (opcional).

**Why this priority**: es donde la insignia aporta valor.

**Independent Test**: un pedido de cuenta verificada muestra ✓; uno sin verificar, no.

**Acceptance Scenarios**:

1. **Given** marco "Solo verificados" al crear, **When** alguien sin verificar quiere entrar,
   **Then** se le explica que tiene que verificarse primero.

---

### Edge Cases

- El número nunca se muestra a nadie: solo la insignia.
- Borrar la cuenta libera el número.
- El administrador puede quitar la insignia a una cuenta marcada como bot.
- Números de otros países: se aceptan con su código.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Los usuarios MUST poder verificar su perfil confirmando un número de celular con un
  código de un solo uso.
- **FR-002**: Un número MUST poder verificar una sola cuenta a la vez.
- **FR-003**: El número MUST NOT mostrarse a otros usuarios ni guardarse visible en el perfil público.
- **FR-004**: Los perfiles verificados MUST mostrar una insignia en perfil, carta, pedidos y listas.
- **FR-005**: MUST haber límite de intentos (5 códigos fallidos → 1 hora de espera; máximo 3 envíos
  de código por día por cuenta).
- **FR-006**: Quien crea un partido MUST poder marcar "Solo verificados".
- **FR-007**: Nadie MUST poder ponerse la insignia sin pasar la verificación.
- **FR-008**: La verificación MUST ser opcional: no verificarse no limita el resto de la app.

### Key Entities

- **Verificación**: usuario, estado (verificado o no), fecha; el número se guarda privado o solo un
  resumen que no permita leerlo.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: La verificación se completa en menos de 1 minuto.
- **SC-002**: El 30% de los usuarios activos se verifica en el primer mes.
- **SC-003**: Las cuentas marcadas como bot bajan un 50% entre las nuevas.

## Assumptions

- El envío de SMS lo hace el servicio de autenticación que ya usa la app; puede tener un costo por
  SMS que el dueño acepta dentro del plan gratuito o de bajo costo.
- No se pide documento de identidad.
