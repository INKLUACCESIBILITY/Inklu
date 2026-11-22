# Hoja de ruta INKLU

**Estado general:** MVP funcional en desarrollo. La implementación del producto está más avanzada que la clasificación anterior de la hoja de ruta. Este documento distingue entre código identificado, validación reportada y trabajo futuro. La presencia de una función en el código no significa que esté lista para producción.

## Fase 1 · Estabilidad del MVP — CERRADA CON VALIDACIÓN FUNCIONAL REPORTADA

La responsable del proyecto comunicó el 19 de noviembre de 2026 pruebas satisfactorias en dispositivos reales de:

- [x] Compilación y generación del APK.
- [x] Recomendaciones y relevancia de ofertas.
- [x] Flujo de postulaciones y notificaciones principales.

**Criterio de cierre:** pruebas funcionales reportadas por la responsable. Esto no sustituye pruebas de seguridad, privacidad, accesibilidad ni una validación integral previa a un piloto externo.

## Fase 2 · Experiencia inclusiva — CERRADA CON VALIDACIÓN FUNCIONAL REPORTADA

El 21 de noviembre de 2026, la responsable del proyecto confirmó que probó los módulos de esta fase y que todas las pruebas realizadas finalizaron sin errores. En la validación adicional del constructor de CV, confirmó la extracción/revisión, edición, guardado y generación/descarga del CV, y comprobó que la postulación se habilita al cargar el CV en PDF.

### 2.1 Centro de accesibilidad

- [x] Preferencias de accesibilidad y ajustes visuales.
- [x] Opciones de tamaño de texto y contraste.
- [x] Etiquetas semánticas y ayudas en controles relevantes.
- [x] Pruebas funcionales reportadas como satisfactorias por la responsable.

### 2.2 Constructor de CV inteligente

- [x] Carga y procesamiento de archivos PDF (formato admitido actualmente; DOC y DOCX quedan fuera del alcance por ahora).
- [x] Extracción de texto y análisis de datos profesionales.
- [x] Apoyo para completar el perfil y gestionar formación, experiencia, habilidades, proyectos y certificaciones.
- [x] Edición de información del perfil y generación/descarga de CV.
- [x] Prueba funcional adicional: se confirmó que una postulación puede completarse después de cargar el CV en PDF.
- [x] Mantener PDF como único formato admitido en esta etapa.

La extracción automática es una propuesta que debe revisar la persona candidata; no debe asumirse que los datos son correctos.

### 2.3 Filtros avanzados y recomendaciones de ofertas

- [x] Filtros por criterios profesionales y características de la oferta, incluidos modalidad, ubicación, categoría y accesibilidad.
- [x] Búsquedas guardadas y coincidencias con nuevas ofertas.
- [x] Motor de recomendaciones basado en carrera, texto del CV, habilidades, experiencia y preferencias, con motivos explicativos.
- [x] Pruebas funcionales reportadas como satisfactorias por la responsable.

El motor actual es determinista; no debe describirse como un modelo de IA entrenado.

### 2.4 Seguimiento de postulaciones

- [x] Estados e historial de postulaciones.
- [x] Notificaciones internas de cambios.
- [x] Retiro de postulaciones.
- [x] Funcionalidades de gestión de postulaciones desde el lado de la empresa.
- [x] Pruebas funcionales reportadas como satisfactorias por la responsable.

**Alcance del cierre:** cierre de la validación funcional comunicada por la responsable. No equivale a una auditoría de seguridad, privacidad, conformidad WCAG ni autorización para abrir un piloto externo.

## Fase 3 · Ecosistema laboral — EN VALIDACIÓN

Los componentes principales están presentes en el código. La conversación empresa–candidato ya fue probada manualmente por la responsable; los controles de acceso, persistencia y administración todavía requieren pruebas específicas.

### 3.1 Comunicación empresa–candidato
- [x] La responsable confirmó que empresa y candidato ya pueden comunicarse mediante el chat.
- [x] La notificación de mensaje permite acceder a la conversación correspondiente.
- [x] La responsable confirmó que los mensajes permanecen visibles después de cerrar sesión y volver a iniciar sesión.
- [x] La responsable confirmó que una tercera cuenta no puede leer conversaciones ajenas ni enviar mensajes a ellas.
- [x] La responsable confirmó que los mensajes se muestran en el orden correcto y que las respuestas se actualizan correctamente entre candidato y empresa.
- [x] La responsable confirmó que, al intentar enviar sin conexión, la aplicación muestra un aviso de error.
- [x] La responsable confirmó que, al restablecer la conexión, el chat vuelve a funcionar y el mensaje se envía correctamente sin duplicarse.

### 3.2 Verificación de empresas
- **Implementado en código, pendiente de pruebas:** registro del RUC, verificación de correo y carga de constancia de RUC en PDF/JPG/JPEG/PNG (máximo 5 MB), con validación de firma del archivo y almacenamiento privado asociado a la empresa.
- [ ] Ejecutar CI y pruebas de integración del nuevo endpoint y del selector de archivos en Android.
- [x] Backend: endpoints administrativos protegidos por lista privada `ADMIN_EMAILS` para listar solicitudes pendientes, descargar constancias y aprobar/rechazar con motivo.
- [x] Backend: registrar administrador revisor y fecha de revisión; limpiar esos datos cuando la empresa vuelva a presentar documentación.
- [ ] Configurar `ADMIN_EMAILS` en Render con el correo de la persona administradora autorizada.
- [ ] Ejecutar CI y pruebas de integración de los endpoints administrativos y validar autorización con cuentas reales de prueba.
- [ ] Construir la interfaz del panel administrativo y conectar listado, revisión documental, aprobación/rechazo.
- [ ] Mostrar el resultado de revisión en la aplicación de empresa y comprobarlo en Android.
- [ ] Confirmar en pruebas que una cuenta de empresa no puede acceder a documentos de otra empresa.

La verificación del correo no equivale a verificar la identidad legal de la empresa. Registrar un RUC tampoco demuestra por sí solo que la documentación haya sido revisada.

### 3.3 Panel administrativo y reportes
- **Pendiente de validación funcional:** confirmar alcance, roles, métricas, controles y reportes disponibles antes de considerarlos terminados.

## Fase 4 · Modelo de negocio y escalamiento — PENDIENTE

- [ ] Definir e implementar el modelo Freemium.
- [ ] Planes de pago para empresas.
- [ ] Periodo inicial gratuito de tres meses para postulantes y posterior esquema de pago, sujeto a validación del modelo.
- [ ] Integrar un proveedor de pagos y gestionar suscripciones, renovaciones, cancelaciones y comprobantes.
- [ ] Definir límites de uso, beneficios por plan y soporte al usuario.
- [ ] Evaluar operación, monitoreo, escalabilidad y soporte para el piloto.

## Calidad continua y criterios de salida

- Mantener verdes los flujos de CI de backend y Flutter: análisis estático, pruebas automatizadas y compilación Android.
- Reducir duplicación entre workflows y unificar versiones de Flutter cuando sea conveniente.
- No abrir un piloto externo hasta cerrar los bloqueadores de `PILOT_READINESS.md`.
- Registrar evidencias por versión/commit, dispositivo, rol de prueba, resultado esperado y resultado obtenido.
- Usar exclusivamente datos ficticios durante las pruebas de integración y seguridad.

**Última revisión documental:** 21 de noviembre de 2026.
