# Pruebas de la API con JWT (Postman)

Base: `http://localhost/gfi_api/app/api/route.php`

**1. Login:** `POST ?controller=login&action=login` con body JSON:
```json
{ "correo": "demo@gfi.com", "contrasena": "gfi12345" }
```
Copia el `token` de la respuesta y úsalo en cada petición: pestaña **Authorization → Bearer Token**. Dura 1 hora.

Para probar "id de otro usuario" se usan los registros de `prueba@gfi.com` (usuario 2), que el usuario demo no debe poder ver ni modificar.

---

## Login

| # | Petición | Body | Esperado | Probado |
|---|---|---|---|---|
| 1 | POST `?controller=login&action=login` | `{"correo":"demo@gfi.com","contrasena":"gfi12345"}` | 200 + token | ✅ |
| 2 | POST mismo, contraseña incorrecta | `{"correo":"demo@gfi.com","contrasena":"x"}` | 401 | ✅ |
| 3 | POST sin datos | `{}` | 400 | ✅ |
| 4 | GET `?controller=login&action=login` | | 405 | ✅ |
| 5 | GET `?controller=nada&action=index` | | 404 | ✅ |

## Registro (no lleva token)

| # | Petición | Body | Esperado | Probado |
|---|---|---|---|---|
| 1 | POST `?controller=registro&action=create` | `{"nombre":"Ana","correo":"ana@gfi.com","contrasena":"secreta1"}` | 201 | ✅ |
| 2 | Mismo correo otra vez | igual | 409 | ✅ |
| 3 | Datos vacíos o correo inválido | `{"nombre":"","correo":"malo","contrasena":"1"}` | 400 | ✅ |
| 4 | Contraseña de menos de 6 caracteres | `{"nombre":"X","correo":"x@x.com","contrasena":"123"}` | 400 | ✅ |
| 5 | GET `?controller=registro&action=create` | | 405 | ✅ |

## Por módulo

Cambia `X` por `ingresos`, `egresos`, `deudas`, `metas` o `reportes`. Ids del usuario 2 (para la prueba 6): ingresos `4`, egresos `5`, deudas `2`, metas `2`, reportes `3`.

| # | Petición | Body | Esperado | Probado |
|---|---|---|---|---|
| 1 | GET `?controller=X&action=index` | | 200 | ✅ los 5 |
| 2 | GET index **sin token** | | 401 | ✅ los 5 |
| 3 | DELETE `?controller=X&action=index` (método equivocado) | | 405 | ✅ los 5 |
| 4 | POST `?controller=X&action=create` con datos inválidos | ver abajo | 400 | ✅ los 5 |
| 5 | GET `?controller=X&action=show&id=999999` | | 404 | ✅ los 5 |
| 6 | PUT / DELETE con `id` de otro usuario | | 404 | ✅ los 5 |
| 7 | PUT `?controller=X&action=update` **sin id** | | 400 | ✅ los 5 |
| 8 | POST create válido | ver abajo | 201 | ✅ los 5 |
| 9 | PUT `?controller=X&action=update&id=<nuevo>` válido | ver abajo | 200 | ✅ los 5 |
| 10 | DELETE `?controller=X&action=delete&id=<nuevo>` | | 200 | ✅ los 5 |
| 11 | Token vencido / firmado con otra clave | | 401 | ✅ |
| 12 | Usuario sin suscripción | | 403 | No aplica (la app no tiene suscripciones) |

### Bodies de ejemplo

**ingresos**
- Válido: `{"fecha":"2026-11-30","categoria":"Ventas","descripcion":"Venta","monto":150.50}`
- Inválido: `{"fecha":"30/11/2026","categoria":"Ventas","monto":"x"}`

**egresos**
- Válido: `{"fecha":"2026-11-30","categoria":"Comida","descripcion":"Tacos","monto":120}`
- Inválido: `{"fecha":"2026-11-30","categoria":"Comida","descripcion":"","monto":0}`

**deudas**
- Válido: `{"nombreDeuda":"Tarjeta","montoTotal":3000,"saldoPendiente":3000,"tasaInteresAnual":30,"pagoMensual":500.75,"mesesRestantes":6,"fechaProximoPago":"2026-12-30"}`
- Inválido: `{"nombreDeuda":"","montoTotal":-1}`

**metas**
- Válido: `{"titulo":"Laptop","actual":0,"total":15000,"fecha":"2027-03-01"}`
- Inválido: `{"titulo":"","total":0}`

**reportes**
- Válido: `{"titulo":"Gastos de diciembre","tipo":"egresos","fecha_inicio":"2026-12-01","fecha_fin":"2026-12-31","tipo_grafica":"circular","observaciones":""}`
- Inválido: `{"titulo":"X","tipo":"otro","fecha_inicio":"2026-12-01","fecha_fin":"2026-11-01"}`
- `GET ?controller=reportes&action=show&id=1` devuelve el reporte con `resumen`: `total_ingresos`, `total_egresos`, `balance` y `categorias` (con los datos de prueba: 12350.5, 9149 y 3201.5).

> Aunque mandes `idUsuario` en el body, la API lo ignora: el usuario siempre sale del token.

---

## Notas
- Un token con formato inválido (por ejemplo `abc.def.ghi`) responde **400 "Token inválido."**, igual que el `TokenJWT.php` de referencia. Un token vencido o con firma incorrecta responde **401**.
- `route.php` tiene encabezados CORS y responde **204** a `OPTIONS`, para que la app funcione en Chrome.
