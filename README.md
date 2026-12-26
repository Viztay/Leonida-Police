# Leonida Police para VIctory Suspect

**Versión de prueba 0.7.0-suspect.1** · Windows x64 · Modo historia · Adaptación de **Viztay**

Entra de servicio en Key Lento desde la radio portátil, elige indicativo y atiende avisos de la central en español. Esta edición incluye el menú, el banco de voces en español, los controles de tráfico y la terminal de datos del proyecto base.

> **Estado del port** · El adaptador de VISE está compilado y probado con un anfitrión simulado. Falta validar la instalación y una patrulla completa dentro de Suspect. Haz una copia de tu partida antes de probarlo. Esta edición es independiente del equipo de VIctory Suspect.

[Instalación](#instalación) · [Controles](#controles) · [Diagnóstico](#diagnóstico) · [Créditos](#créditos)

## Instalación

Se necesita [VIctory Suspect 2.0.1](https://github.com/DKSus17/Suspect/releases/tag/v2.0.1) con **VISE 0.9.5**, el juego **1.0.2.1** y Windows PowerShell 5.1 de 64 bits. No necesitas Python ni Visual Studio para jugar.

1. En el launcher, selecciona el motor **2.0.1** y activa VISE. Entra en modo historia, comprueba que **Insert** abre el menú y cierra el juego y el launcher. Esta primera sesión genera el registro que lee el instalador.
2. En **Releases**, descarga `LeonidaPolice-Suspect-0.7.0-suspect.1.zip`. Haz clic derecho en el ZIP y elige **Extraer todo** en una carpeta fuera del juego.
3. Abre la carpeta extraída y ejecuta **Instalar.cmd**. Comprueba el destino y escribe **S** para continuar.
4. Si falta el puente ViceHook, aparece una segunda pregunta. Al aceptar, el instalador descarga el [paquete oficial de VISE 0.9.5 para Windows](https://github.com/letilav0/VISE/releases/tag/v0.9.5), coteja el SHA-256 con el publicado por GitHub y extrae únicamente `compat\ViceHook.dll`. Sin confirmación o sin una huella verificable, se detiene. Si ya hay un puente compatible, no realiza la descarga.
5. Arranca Suspect de nuevo. En modo libre, cierra el teléfono y el menú de VISE. Pulsa **T → Policía de Key Lento → Entrar de servicio** y elige un indicativo.

La ruta predeterminada es `%LOCALAPPDATA%\VIctorySuspect\versions\v2.0.1`. Si moviste el motor, abre PowerShell en la carpeta extraída y usa `.\Suspect.ps1 -Modo Instalar -Ruta 'D:\Suspect\versions\v2.0.1'` con tu ruta real. Si Windows bloquea los scripts, consulta la [instalación manual](docs/MANUAL.md).

**No mezcles instalaciones.** Esta edición utiliza `plugins\LeonidaPolice.asi` y una carpeta independiente `LeonidaPolice` al lado de `vise_core.dll`. Conserva los archivos de LMB en su propia instalación. No copies otra versión de VISE, ni renombres la DLL como ASI. No necesitas crear `mods` ni cambiar `scripts`.

## Controles

| Acción | Tecla predeterminada |
|---|---|
| Abrir o cerrar la radio policial | T |
| Desplazarse por el menú | ↑ y ↓ |
| Confirmar | Intro o → |
| Volver | ← |
| Acción contextual | 0 del teclado numérico |
| Abrir la terminal de datos | 5 del teclado numérico |
| Abrir el menú de VISE | Insert |

Los controles personalizados se guardan en `LeonidaPolice\LeonidaPolice.ini`. **Key Lento** es el departamento habilitado en el proyecto base. Hamlet City y el resto siguen pendientes. Esta edición no incluye el complemento opcional VIbrant FR.

## Actualización y desinstalación

Cierra el juego y el launcher antes de realizar cambios. Usa los archivos de la raíz del ZIP.

| Archivo | Función |
|---|---|
| `Comprobar.cmd` | Muestra la versión detectada, el estado de los archivos y los mensajes recientes del adaptador. No instala nada. |
| `Actualizar.cmd` | Actualiza los archivos gestionados y recupera los que falten. Respeta los ajustes, las ubicaciones de la comisaría y el historial de la terminal. |
| `Desinstalar.cmd` | Retira el adaptador y los archivos de ejecución registrados. Conserva los INI personales, el historial y el puente de VISE compartido. |

Si el instalador encuentra archivos ajenos o modificados, se detiene. Las copias manuales se mantienen siguiendo la [guía manual](docs/MANUAL.md). Una versión nueva del motor puede generar otra carpeta y requiere una nueva comprobación.

## Diagnóstico

Después del primer intento, cierra el juego y ejecuta **Comprobar.cmd**. Busca estas marcas en `vise.log`, dentro de la carpeta del motor.

| Resultado | Qué revisar |
|---|---|
| Ninguna marca LP-S | Comprueba que arrancaste el motor correcto y que VISE reconoce el ASI en `plugins`. |
| LP-S00 | VISE registró el adaptador. Entra en una partida y espera a que se inicie la patrulla. |
| LP-S01 | Revisa la versión del juego y vuelve a entrar en modo historia. |
| LP-S02 o LP-S03 | Falta el puente o no ofrece la interfaz requerida. Comprueba ViceHook con el launcher cerrado. |
| LP-S04 | Hay otra copia de la patrulla cargada. Revisa las versiones antiguas antes de volver a iniciar. |
| LP-S05 a LP-S08 | Revisa la carpeta del motor y los archivos del paquete. Usa Actualizar si instalaste con el asistente. |
| LP-S09 | Windows cargó la DLL. Comprueba después que puedes entrar y salir de servicio y oír la radio. |
| LP-S10 o LP-S11 | El GPS, el viaje a comisaría o algunos servicios pueden estar limitados. |

Si la radio no aparece, revisa `LeonidaPolice\LeonidaPolice.log` y `LeonidaPolice\LeonidaPolice-render.log`. La interfaz policial usa DirectX 12. Que funcione el menú de VISE en su capa externa DirectX 11 no garantiza que se dibuje la radio. Mantén la configuración de generación de fotogramas durante la primera prueba y anótala en el informe.

Para comunicar un fallo, indica las versiones, el paso que falla y las líneas relevantes. Oculta las rutas personales. No publiques partidas ni bases de datos del MDT. El mod no admite recarga en caliente. Reinicia el juego entre pruebas.

## Créditos

**Viztay** · Adaptación de Leonida Police, localización al español e integración experimental con Suspect.

Derivado de [Florinida FR 0.7.0 de ItsMK1](https://github.com/ItsMK1/florinida-fr). Gracias a letilav0 y colaboradores de VISE, a los autores de ViceHook, a DutchxArms por CopHolster, a Proper por VIbrant y a los colaboradores del renderizador de ScriptHook VI.

El código del proyecto base y las adaptaciones se ofrecen bajo [GPL-3.0-only](LICENSE). Las bibliotecas y los recursos de terceros conservan sus propios avisos y condiciones. Consulta los [créditos completos](src/policia/CREDITS.md), los [avisos de patrulla](src/policia/patrol/NOTICE.md) y la [documentación técnica](docs/DESARROLLO.md).

El paquete no contiene el juego, el launcher ni una distribución completa de VISE. Proyecto de la comunidad sin afiliación oficial con Rockstar Games.
