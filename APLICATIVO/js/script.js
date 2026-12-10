// RIDE MOTORS - SISTEMA DE GESTIÓN --- :)

const API_URL = "http://localhost:3000";

let usuarioActual = null;
let idEditando = null;
let moduloActual = null;

const $ = id => document.getElementById(id);

// CONFIGURACIÓN DE LOS MÓDULOS --- :)

const configuraciones = {
    users: {
        titulo: "Usuarios",
        endpoint: "usuarios",
        filtro: null,
        campos: [
            ["nombre", "Nombres", "text"],
            ["apellido", "Apellidos", "text"],
            ["tipoDocumento", "Tipo de documento", "select", ["CC", "CE", "TI", "Pasaporte"]],
            ["numeroDocumento", "Número de documento", "text"],
            ["correoElectronico", "Correo electrónico", "email"],
            ["telefono", "Teléfono", "tel"],
            ["contrasena", "Contraseña", "password"],
            ["tipoUsuario", "Rol", "select", ["Administrador", "Mecánico", "Cliente"]]
        ],
        columnas: ["nombre", "apellido", "correoElectronico", "telefono", "tipoUsuario", "activo"]
    },

    customers: {
        titulo: "Clientes",
        endpoint: "usuarios",
        filtro: usuario => usuario.tipoUsuario === "Cliente",
        campos: [
            ["nombre", "Nombres", "text"],
            ["apellido", "Apellidos", "text"],
            ["tipoDocumento", "Tipo de documento", "select", ["CC", "CE", "TI", "Pasaporte"]],
            ["numeroDocumento", "Número de documento", "text"],
            ["correoElectronico", "Correo electrónico", "email"],
            ["telefono", "Teléfono", "tel"]
        ],
        columnas: ["nombre", "apellido", "numeroDocumento", "correoElectronico", "telefono"]
    },

    vehicles: {
        titulo: "Vehículos",
        endpoint: "vehiculos",
        campos: [
            ["placa", "Placa", "text"],
            ["marca", "Marca", "text"],
            ["modelo", "Modelo", "text"],
            ["año", "Año", "number"],
            ["tipo", "Tipo de vehículo", "select", ["Motocicleta", "Automóvil", "Otro"]],
            ["propietario", "Nombre del propietario", "text"],
            ["documentoPropietario", "Documento del propietario", "text"]
        ],
        columnas: ["placa", "marca", "modelo", "año", "tipo", "propietario"]
    },

    appointments: {
        titulo: "Citas",
        endpoint: "citas",
        campos: [
            ["cliente", "Cliente", "text"],
            ["vehiculo", "Vehículo", "text"],
            ["servicio", "Servicio solicitado", "text"],
            ["fecha", "Fecha", "date"],
            ["hora", "Hora", "time"],
            ["mecanico", "Mecánico asignado", "text"],
            ["estado", "Estado", "select", ["Pendiente", "Confirmada", "En proceso", "Finalizada", "Cancelada"]]
        ],
        columnas: ["cliente", "vehiculo", "servicio", "fecha", "hora", "mecanico", "estado"]
    },

    services: {
        titulo: "Servicios",
        endpoint: "servicios",
        campos: [
            ["nombre", "Nombre del servicio", "text"],
            ["descripcion", "Descripción", "textarea"],
            ["cliente", "Cliente", "text"],
            ["vehiculo", "Vehículo", "text"],
            ["mecanico", "Mecánico", "text"],
            ["fechaInicio", "Fecha de inicio", "date"],
            ["estado", "Estado", "select", ["Pendiente", "En proceso", "Finalizado"]],
            ["valor", "Valor del servicio", "number"]
        ],
        columnas: ["nombre", "cliente", "vehiculo", "mecanico", "fechaInicio", "estado", "valor"]
    },

    history: {
        titulo: "Historial",
        endpoint: "historial",
        campos: [
            ["cliente", "Cliente", "text"],
            ["vehiculo", "Vehículo", "text"],
            ["servicio", "Servicio realizado", "text"],
            ["mecanico", "Mecánico", "text"],
            ["fecha", "Fecha", "date"],
            ["observaciones", "Observaciones", "textarea"]
        ],
        columnas: ["cliente", "vehiculo", "servicio", "mecanico", "fecha", "observaciones"],
        soloLectura: true
    }
};

// MÓDULOS Y PERMISOS POR ROL --- :)

const modulosPorRol = {
    Administrador: [
        "users", "customers", "vehicles",
        "appointments", "services", "history"
    ],

    Mecánico: [
        "appointments", "vehicles",
        "services", "history"
    ],

    Cliente: [
        "vehicles", "appointments",
        "services", "history"
    ]
};

const nombresCliente = {
    vehicles: "Mis vehículos",
    appointments: "Mis citas",
    services: "Mis servicios",
    history: "Reportes"
};

const descripcionesCliente = {
    vehicles: "Consulta tus vehículos",
    appointments: "Consulta tus citas",
    services: "Revisa tus servicios",
    history: "Consulta tu historial"
};

// CONEXIÓN CON JSON SERVER --- :)

async function consultarAPI(endpoint, opciones = {}) {
    const respuesta = await fetch(`${API_URL}/${endpoint}`, {
        ...opciones,
        headers: {
            "Content-Type": "application/json",
            ...(opciones.headers || {})
        }
    });

    if (!respuesta.ok) {
        throw new Error("Error al comunicarse con el servidor.");
    }

    if (respuesta.status === 204) return null;

    return respuesta.json();
}

function escaparHTML(valor) {
    return String(valor ?? "").replace(/[&<>"']/g, caracter => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#039;"
    })[caracter]);
}

// INICIO DE LA APLICACIÓN --- :)

document.addEventListener("DOMContentLoaded", () => {
    const usuarioGuardado = localStorage.getItem("UsuarioActual");
    const tokenGuardado = localStorage.getItem("TokenSesion");

    if (usuarioGuardado && tokenGuardado) {
        try {
            const datosToken = JSON.parse(
                decodeURIComponent(escape(atob(tokenGuardado)))
            );

            if (datosToken.vence && datosToken.vence < Date.now()) {
                cerrarSesion();
                return;
            }

            usuarioActual = JSON.parse(usuarioGuardado);
            mostrarPanel();

        } catch {
            cerrarSesion();
        }
    } else {
        mostrarInicioSesion();
    }

    actualizarFecha();
    configurarEventos();
});

// LOGIN Y REGISTRO --- :)

const formularioLogin = document.querySelector(".formulario__login");
const formularioRegistro = document.querySelector(".formulario__register");
const contenedorFormularios = document.querySelector(".contenedor__login-register");
const cajaTraseraLogin = document.querySelector(".caja__trasera-login");
const cajaTraseraRegistro = document.querySelector(".caja__trasera-register");

let vistaAuth = "login";


function aplicarVistaAuth() {
    if (!formularioLogin || !formularioRegistro) return;

    const escritorio = window.innerWidth > 850;
    const esLogin = vistaAuth === "login";

    formularioLogin.style.display = esLogin ? "block" : "none";
    formularioRegistro.style.display = esLogin ? "none" : "block";

    if (escritorio) {
        contenedorFormularios.style.left = esLogin ? "10px" : "410px";

        cajaTraseraLogin.style.display = "block";
        cajaTraseraRegistro.style.display = "block";

        cajaTraseraLogin.style.opacity = esLogin ? "0" : "1";
        cajaTraseraRegistro.style.opacity = esLogin ? "1" : "0";
    } else {
        contenedorFormularios.style.left = "0px";

        cajaTraseraLogin.style.display = esLogin ? "none" : "block";
        cajaTraseraRegistro.style.display = esLogin ? "block" : "none";
    }
}

window.addEventListener("resize", aplicarVistaAuth);

function mostrarInicioSesion() {
    vistaAuth = "login";

    $("loginModal").hidden = false;
    $("loginModal").style.display = "flex";

    $("app-container").hidden = true;
    $("app-container").style.display = "none";

    aplicarVistaAuth();
}

function mostrarRegistro() {
    vistaAuth = "register";

    $("loginModal").hidden = false;
    $("loginModal").style.display = "flex";

    $("app-container").hidden = true;
    $("app-container").style.display = "none";

    aplicarVistaAuth();
}

// MOSTRAR PANEL PRINCIPAL --- :)

function mostrarPanel() {
    $("loginModal").hidden = true;
    $("loginModal").style.display = "none";

    $("app-container").hidden = false;
    $("app-container").style.display = "flex";

    // LA NEVEGACIÓN SUPERIOR NO SE UTILIZA
    // LOS MÓDULOS SE ABREN EXCLUSIVAMENTE DESDE LAS BURBUJAS
    const navegacion = $("navigation");

    if (navegacion) {
        navegacion.hidden = true;
    }

    $("dashboardContent").classList.remove("d-none");
    $("moduleContent").classList.add("d-none");
    $("aboutContent")?.classList.add("d-none");

    actualizarInformacionUsuario();
    const dashboardExtras = $("dashboardExtras");

if (dashboardExtras) {
    dashboardExtras.hidden = usuarioActual.tipoUsuario !== "Cliente";
}
    configurarNavegacion();
    aplicarPreferenciasUsuario();
    mostrarActividadReciente();
    cargarProximaCita();
    cargarSeguimientoVehiculo();

    window.scrollTo(0, 0);
}


function mostrarMensaje(mensaje) {
    const notificacion = $("toast");

    if (!notificacion) return;

    notificacion.textContent = mensaje;
    notificacion.classList.add("show");

    clearTimeout(window.toastTimer);

    window.toastTimer = setTimeout(() => {
        notificacion.classList.remove("show");
    }, 3500);
}

// OBTENER MÓDULOS PERMITIDOS --- :)

function obtenerModulosPermitidos() {
    if (!usuarioActual) return [];

    return modulosPorRol[usuarioActual.tipoUsuario] || [];
}

// CONFIGURAR PÁGINA SEGÚN EL ROL --- :)

function configurarNavegacion() {
    if (!usuarioActual) return;

    const rol = usuarioActual.tipoUsuario;
    const permitidas = obtenerModulosPermitidos();

    // CONÓCENOS SOLO ESTÁ DISPONIBLE PARA LOS CLIENTES
const botonConocenos = $("aboutButton");

if (botonConocenos) {
    botonConocenos.hidden = rol !== "Cliente";
}

    // OCULTAR LA NEVEGACIÓN SUPERIOR
    if ($("navigation")) {
        $("navigation").hidden = true;
    }

    // MOSTRAR ÚNICAMENTE LAS BURBUJAS AUTORIZADAS
    document.querySelectorAll("#moduleCards [data-page]").forEach(tarjeta => {
        const modulo = tarjeta.dataset.page;
        const permitido = permitidas.includes(modulo);

        tarjeta.hidden = !permitido;

        if (!permitido) return;

        // CAMBIAR LOS NOMBRES DE LOS MÓDULOS DEL CLIENTE
        const titulo = tarjeta.querySelector("strong");
        const descripcion = tarjeta.querySelector("small");

        if (rol === "Cliente") {
            if (titulo) {
                titulo.textContent = nombresCliente[modulo] || configuraciones[modulo].titulo;
            }

            if (descripcion) {
                descripcion.textContent = descripcionesCliente[modulo] || "";
            }
        } else {
            if (titulo) {
                titulo.textContent = configuraciones[modulo].titulo;
            }

            if (descripcion) {
                descripcion.textContent = obtenerDescripcionModulo(modulo);
            }
        }
    });

    // VIDEO EXCLUSIVO DEL CLIENTE
    const videoCliente = $("clientWelcomeVideo");
    const video = $("welcomeVideo");

    if (videoCliente) {
        const esCliente = rol === "Cliente";

        videoCliente.classList.toggle("d-none", !esCliente);
        videoCliente.hidden = !esCliente;

        if (!esCliente && video) {
            video.pause();
            video.currentTime = 0;
        }
    }

    // LA PANTALLA PRINCIPAL NO TENDRÁ ESTADÍSTICAS NI TABLA DE CITAS
    if ($("statsGrid")) {
        $("statsGrid").hidden = true;
    }

    const tarjetasContenido = document.querySelectorAll(
        "#dashboardContent > .content-card"
    );

    // OCULTAR LA TARJETA DE CITAS RECIENTES
    if (tarjetasContenido[0]) {
        tarjetasContenido[0].hidden = true;
    }

    // MANTENER LA ACTIVIDAD RECIENTE
    if (tarjetasContenido[1]) {
        tarjetasContenido[1].hidden = false;
    }
}

function obtenerDescripcionModulo(modulo) {
    const descripciones = {
        users: "Gestiona las cuentas del sistema",
        customers: "Consulta la información de clientes",
        vehicles: "Administra los vehículos",
        appointments: "Gestiona las citas del taller",
        services: "Consulta y administra servicios",
        history: "Consulta los procesos realizados"
    };

    return descripciones[modulo] || "";
}

// BIENVENIDA Y DATOS DEL USUARIO --- :)

function actualizarInformacionUsuario() {
    if (!usuarioActual) return;

    const nombre = usuarioActual.nombre || "";
    const apellido = usuarioActual.apellido || "";
    const nombreCompleto = `${nombre} ${apellido}`.trim();

    const iniciales = (
        nombre.charAt(0) + apellido.charAt(0)
    ).toUpperCase();

    $("topName").textContent = nombre;
    $("topAvatar").textContent = iniciales || "RM";
    $("profileRole").textContent = usuarioActual.tipoUsuario;

    let saludo = `¡Bienvenido, ${nombre}!`;

    if (usuarioActual.tipoUsuario === "Administrador") {
        saludo = `¡Bienvenido, ${nombre}!`;
    }

    if (usuarioActual.tipoUsuario === "Mecánico") {
        saludo = `¡Bienvenido, ${nombre}!`;
    }

    $("welcomeTitle").textContent = saludo;
    $("welcomeTitle").dataset.defaultTitle = saludo;

    if ($("welcomeSubtitle")) {
        $("welcomeSubtitle").textContent =
            usuarioActual.tipoUsuario === "Cliente"
                ? "Nos alegra tenerte en Ride Motors. Aquí puedes consultar tus vehículos y servicios."
                : `Bienvenido al panel de ${usuarioActual.tipoUsuario.toLowerCase()} de Ride Motors.`;
    }

    configurarNavegacion();
}

// ACTIVIDAD RECIENTE --- :)

function mostrarActividadReciente() {
    if (!$("activityList")) return;

    $("activityList").innerHTML = `
        <article class="activity-item">
            <span class="activity-icon">
                <i class="bi bi-person-check" aria-hidden="true"></i>
            </span>

            <section>
                <strong>Sesión iniciada</strong>
                <small>Bienvenido a Ride Motors.</small>
            </section>
        </article>
    `;
}

// NAVEGACIÓN DESDE LAS BURBUJAS --- :)

document.addEventListener("click", evento => {
    const burbuja = evento.target.closest("#moduleCards [data-page]");

    if (!burbuja || burbuja.hidden) return;

    evento.preventDefault();

    const modulo = burbuja.dataset.page;

    if (!obtenerModulosPermitidos().includes(modulo)) {
        mostrarMensaje("No tienes permiso para acceder a este módulo.");
        return;
    }

    abrirModulo(modulo);

    window.scrollTo({
        top: 0,
        behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
    });
});

// REGRESAR AL INICIO --- :)

function regresarAlInicio() {
    moduloActual = null;
    idEditando = null;

    $("moduleContent").classList.add("d-none");
    $("dashboardContent").classList.remove("d-none");

        mostrarActividadReciente();
    cargarProximaCita();
    cargarSeguimientoVehiculo();

    window.scrollTo({
        top: 0,
        behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
    });
}

// PÁGINA CONÓCENOS --- :)

function abrirConocenos() {

    // Verificar que el usuario sea cliente.
    if (!usuarioActual || usuarioActual.tipoUsuario !== "Cliente") {
        mostrarMensaje("No tienes permiso para acceder a esta página.");
        return;
    }

    moduloActual = null;
    idEditando = null;

    $("dashboardContent").classList.add("d-none");
    $("moduleContent").classList.add("d-none");
    $("aboutContent").classList.remove("d-none");

    window.scrollTo({
        top: 0,
        behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
    });
}

// ACCIONES GENERALES --- :)

function configurarEventos() {
    document.addEventListener("click", evento => {
        const elemento = evento.target.closest("[data-action]");

        if (!elemento) return;

        evento.preventDefault();

        const accion = elemento.dataset.action;

        if (accion === "go-register") mostrarRegistro();

        if (accion === "go-login") mostrarInicioSesion();

        if (accion === "forgot-password") {
            mostrarMensaje("Solicita al administrador la recuperación de tu cuenta.");
        }

        if (accion === "new-appointment") {
            abrirModulo("appointments");
            setTimeout(() => mostrarFormulario(), 100);
        }
    });

    // BOTÓN PARA MOSTRAR U OCULTAR CONTRASEÑA
    $("showPassword")?.addEventListener("click", () => {
        const campo = $("loginPassword");
        const icono = document.querySelector("#showPassword i");

        campo.type = campo.type === "password" ? "text" : "password";

        icono?.classList.toggle("bi-eye");
        icono?.classList.toggle("bi-eye-slash");
    });

// ABRIR PÁGINA CONÓCENOS
$("aboutButton")?.addEventListener("click", abrirConocenos);

// VOLVER DESDE CONÓCENOS AL INICIO
$("backFromAbout")?.addEventListener("click", regresarAlInicio);

    // Cerrar sesión.
    $("logoutBtn")?.addEventListener("click", () => {
        cerrarSesion();
        mostrarMensaje("Sesión cerrada correctamente.");
    });

    configurarAccesibilidad();
}

// REGISTRO DE CLIENTES --- :)

$("registerForm").addEventListener("submit", async evento => {
    evento.preventDefault();

    const usuario = {
        nombre: $("registerName").value.trim(),
        apellido: $("registerLastName").value.trim(),
        tipoDocumento: $("registerDocumentType").value,
        numeroDocumento: $("registerDocument").value.trim(),
        correoElectronico: $("registerEmail").value.trim().toLowerCase(),
        telefono: $("registerPhone").value.trim(),
        contrasena: $("registerPassword").value,
        tipoUsuario: "Cliente",
        activo: true
    };

    if (usuario.contrasena.length < 8) {
        mostrarMensaje("La contraseña debe tener mínimo 8 caracteres.");
        return;
    }

    if (usuario.contrasena !== $("confirmPassword").value) {
        mostrarMensaje("Las contraseñas no coinciden.");
        return;
    }

    try {
        const usuarios = await consultarAPI("usuarios");

        if (usuarios.some(u =>
            u.correoElectronico.toLowerCase() === usuario.correoElectronico
        )) {
            mostrarMensaje("Este correo ya está registrado.");
            return;
        }

        if (usuarios.some(u =>
            u.numeroDocumento === usuario.numeroDocumento
        )) {
            mostrarMensaje("Este documento ya está registrado.");
            return;
        }

        await consultarAPI("usuarios", {
            method: "POST",
            body: JSON.stringify(usuario)
        });

        $("registerForm").reset();
        $("loginName").value = usuario.correoElectronico;

        mostrarInicioSesion();
        mostrarMensaje("¡Cuenta creada correctamente!");

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible registrar la cuenta.");
    }
});

// INICIO DE SESIÓN --- :)

$("loginForm").addEventListener("submit", async evento => {
    evento.preventDefault();

    const correo = $("loginName").value.trim().toLowerCase();
    const contrasena = $("loginPassword").value;

    try {
        const usuarios = await consultarAPI(
            `usuarios?correoElectronico=${encodeURIComponent(correo)}`
        );

        const usuario = usuarios.find(u =>
            u.correoElectronico.toLowerCase() === correo &&
            u.contrasena === contrasena
        );

        if (!usuario) {
            mostrarMensaje("Correo o contraseña incorrectos.");
            return;
        }

        if (usuario.activo === false) {
            mostrarMensaje("Esta cuenta está desactivada.");
            return;
        }

        usuarioActual = {
            id: usuario.id,
            nombre: usuario.nombre,
            apellido: usuario.apellido,
            correoElectronico: usuario.correoElectronico,
            tipoUsuario: usuario.tipoUsuario
        };

        const token = btoa(unescape(encodeURIComponent(JSON.stringify({
            id: usuario.id,
            correoElectronico: usuario.correoElectronico,
            tipoUsuario: usuario.tipoUsuario,
            vence: Date.now() + 3600000
        }))));

        localStorage.setItem("UsuarioActual", JSON.stringify(usuarioActual));
        localStorage.setItem("TokenSesion", token);

        $("loginForm").reset();

        mostrarPanel();
        mostrarMensaje(`¡Bienvenido a Ride Motors, ${usuario.nombre}!`);

    } catch (error) {
        console.error(error);
        mostrarMensaje("No se pudo conectar con el servidor.");
    }
});

// ABRIR MÓDULOS --- :)

async function abrirModulo(modulo) {
    const configuracion = configuraciones[modulo];

    if (!configuracion || !usuarioActual) return;

    if (!obtenerModulosPermitidos().includes(modulo)) {
        mostrarMensaje("No tienes permiso para acceder a este módulo.");
        return;
    }

    moduloActual = modulo;

    // GUARDAR EL MÓDULO VISITADO EN SESSION STORAGE
    sessionStorage.setItem("ModuloActual", modulo);

    const titulo = usuarioActual.tipoUsuario === "Cliente"
        ? nombresCliente[modulo] || configuracion.titulo
        : configuracion.titulo;

    $("moduleContent").innerHTML = `
        <section class="module-welcome-section">

            <header class="module-welcome-content">
                <span class="welcome-tag">RIDE MOTORS</span>
                <h2>${escaparHTML(titulo)}</h2>
                <p>Consulta y gestiona la información de este módulo.</p>
            </header>

            <footer class="module-welcome-actions">

                <button type="button" class="back-home-button" id="backHome">
                    <i class="bi bi-arrow-left" aria-hidden="true"></i>
                    Volver al inicio
                </button>

                <p class="module-user-greeting">
                    <i class="bi bi-person-circle" aria-hidden="true"></i>
                    ¡Bienvenido a Ride Motors, ${escaparHTML(usuarioActual.nombre)}!
                </p>

            </footer>

        </section>

        <article class="content-card">

            <header class="section-heading">
                <section>
                    <h3>${escaparHTML(titulo)}</h3>
                    <p>Información registrada en el sistema.</p>
                </section>

                ${configuracion.soloLectura ? "" : `
                    <button class="btn btn-main" id="addRecord" type="button">
                        <i class="bi bi-plus-lg" aria-hidden="true"></i>
                        Nuevo registro
                    </button>
                `}
            </header>

            <section id="moduleFormContainer"></section>

            <div class="table-responsive">
                <table class="table">
                    <thead id="moduleHead"></thead>
                    <tbody id="moduleBody"></tbody>
                </table>
            </div>

        </article>
    `;

    // MOSTRAR EL MÓDULO Y OCULTAR LAS OTRAS PÁGINAS
    $("moduleContent").classList.remove("d-none");
    $("dashboardContent").classList.add("d-none");
    $("aboutContent")?.classList.add("d-none");

    // BOTÓN VOLVER AL INICIO
    $("backHome").addEventListener("click", regresarAlInicio);

    // BOTÓN NUEVO REGISTRO
    $("addRecord")?.addEventListener("click", () => {
        mostrarFormulario();
    });

    // CARGAR LOS REGISTROS
    await cargarRegistros();

    window.scrollTo(0, 0);
}

// CONSULTAR REGISTROS --- :)

async function cargarRegistros() {
    const configuracion = configuraciones[moduloActual];

    if (!configuracion) return;

    try {
        let registros = await consultarAPI(configuracion.endpoint);

        if (configuracion.filtro) {
            registros = registros.filter(configuracion.filtro);
        }

        const nombreCompleto =
            `${usuarioActual.nombre} ${usuarioActual.apellido}`.trim();

        if (usuarioActual.tipoUsuario === "Cliente") {
            if (moduloActual === "history") {
                registros = registros.filter(r => r.cliente === nombreCompleto);
            }

            if (moduloActual === "appointments") {
                registros = registros.filter(r => r.cliente === nombreCompleto);
            }

            if (moduloActual === "vehicles") {
                registros = registros.filter(r =>
                    r.propietario === nombreCompleto ||
                    r.documentoPropietario === usuarioActual.numeroDocumento
                );
            }

            if (moduloActual === "services") {
                registros = registros.filter(r => r.cliente === nombreCompleto);
            }
        }

        $("moduleHead").innerHTML = `
            <tr>
                ${configuracion.columnas.map(columna => `
                    <th scope="col">
                        ${escaparHTML(columna.replace(/([A-Z])/g, " $1"))}
                    </th>
                `).join("")}
                ${configuracion.soloLectura ? "" : "<th scope='col'>ACCIONES</th>"}
            </tr>`;

        $("moduleBody").innerHTML = registros.length
            ? registros.map(registro => `
                <tr>
                    ${configuracion.columnas.map(columna => `
                        <td>${escaparHTML(registro[columna] ?? "-")}</td>
                    `).join("")}

                    ${configuracion.soloLectura ? "" : `
                        <td class="text-nowrap">
                            <button
                                class="btn btn-sm btn-outline-primary me-1"
                                data-edit="${escaparHTML(registro.id)}"
                                type="button"
                                aria-label="Editar registro">
                                <i class="bi bi-pencil" aria-hidden="true"></i>
                            </button>

                            <button
                                class="btn btn-sm btn-outline-danger"
                                data-delete="${escaparHTML(registro.id)}"
                                type="button"
                                aria-label="Eliminar registro">
                                <i class="bi bi-trash" aria-hidden="true"></i>
                            </button>
                        </td>
                    `}
                </tr>
            `).join("")
            : `<tr><td colspan="${configuracion.columnas.length + (configuracion.soloLectura ? 0 : 1)}" class="text-center py-4">No hay registros disponibles.</td></tr>`;

        $("moduleBody").querySelectorAll("[data-edit]").forEach(boton => {
            boton.addEventListener("click", () => {
                editarRegistro(boton.dataset.edit);
            });
        });

        $("moduleBody").querySelectorAll("[data-delete]").forEach(boton => {
            boton.addEventListener("click", () => {
                eliminarRegistro(boton.dataset.delete);
            });
        });

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible consultar los registros.");
    }
}

// FORMULARIOS DE REGISTRO Y EDICIÓN --- :)

function mostrarFormulario(registro = {}) {
    const configuracion = configuraciones[moduloActual];

    if (!configuracion || configuracion.soloLectura) return;

    idEditando = registro.id ?? null;

    const camposHTML = configuracion.campos.map(campo => {
        const [nombre, etiqueta, tipo, opciones] = campo;
        const valor = registro[nombre] ?? "";
        const idCampo = `campo-${nombre}`;

        if (tipo === "select") {
            return `
                <fieldset class="col-md-6 mb-3">
                    <label class="form-label" for="${idCampo}">
                        ${escaparHTML(etiqueta)}
                    </label>

                    <select class="form-select" id="${idCampo}" name="${nombre}" required>
                        <option value="">Seleccionar</option>
                        ${opciones.map(opcion => `
                            <option value="${escaparHTML(opcion)}"
                                ${valor === opcion ? "selected" : ""}>
                                ${escaparHTML(opcion)}
                            </option>
                        `).join("")}
                    </select>
                </fieldset>`;
        }

        if (tipo === "textarea") {
            return `
                <fieldset class="col-12 mb-3">
                    <label class="form-label" for="${idCampo}">
                        ${escaparHTML(etiqueta)}
                    </label>
                    <textarea class="form-control" id="${idCampo}"
                        name="${nombre}" rows="3">${escaparHTML(valor)}</textarea>
                </fieldset>`;
        }

        const requerido =
            nombre === "contrasena" && idEditando ? "" : "required";

        return `
            <fieldset class="col-md-6 mb-3">
                <label class="form-label" for="${idCampo}">
                    ${escaparHTML(etiqueta)}
                </label>
                <input class="form-control" id="${idCampo}"
                    type="${tipo}" name="${nombre}"
                    value="${escaparHTML(valor)}" ${requerido}>
            </fieldset>`;
    }).join("");

    $("moduleFormContainer").innerHTML = `
        <form id="recordForm" class="border rounded-3 p-3 mb-4">
            <h4 class="mb-3">
                ${idEditando ? "Editar registro" : "Nuevo registro"}
            </h4>

            <section class="row">
                ${camposHTML}
            </section>

            <footer class="d-flex gap-2">
                <button class="btn btn-main" type="submit">
                    <i class="bi bi-save" aria-hidden="true"></i>
                    Guardar
                </button>

                <button class="btn btn-outline-secondary"
                    type="button" id="cancelForm">
                    Cancelar
                </button>
            </footer>
        </form>`;

    $("cancelForm").addEventListener("click", () => {
        $("moduleFormContainer").innerHTML = "";
        idEditando = null;
    });

    $("recordForm").addEventListener("submit", guardarRegistro);
}


async function editarRegistro(id) {
    try {
        const configuracion = configuraciones[moduloActual];

        const registro = await consultarAPI(
            `${configuracion.endpoint}/${encodeURIComponent(id)}`
        );

        mostrarFormulario(registro);

        $("moduleFormContainer").scrollIntoView({
            behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
        });

    } catch (error) {
        console.error(error);
        mostrarMensaje("No se pudo abrir el registro.");
    }
}

// GUARDAR REGISTROS --- :)

async function guardarRegistro(evento) {
    evento.preventDefault();

    const configuracion = configuraciones[moduloActual];

    if (!configuracion) return;

    const datosFormulario = new FormData(evento.target);
    const datos = Object.fromEntries(datosFormulario.entries());

    if (moduloActual === "users") {
        if (!datos.contrasena && idEditando) {
            const anterior = await consultarAPI(
                `usuarios/${encodeURIComponent(idEditando)}`
            );

            datos.contrasena = anterior.contrasena;
        }

        if (!datos.contrasena || datos.contrasena.length < 8) {
            mostrarMensaje("La contraseña debe tener mínimo 8 caracteres.");
            return;
        }

        datos.activo = true;
    }

    if (moduloActual === "customers") {
        datos.tipoUsuario = "Cliente";
        datos.activo = true;
    }

    if (moduloActual === "appointments" && !datos.estado) {
        datos.estado = "Pendiente";
    }

    try {
        if (idEditando) {
            const registroAnterior = await consultarAPI(
                `${configuracion.endpoint}/${encodeURIComponent(idEditando)}`
            );

            await consultarAPI(
                `${configuracion.endpoint}/${encodeURIComponent(idEditando)}`,
                {
                    method: "PUT",
                    body: JSON.stringify({
                        ...registroAnterior,
                        ...datos
                    })
                }
            );

            if (
                moduloActual === "services" &&
                datos.estado === "Finalizado" &&
                registroAnterior.estado !== "Finalizado"
            ) {
                await consultarAPI("historial", {
                    method: "POST",
                    body: JSON.stringify({
                        cliente: datos.cliente,
                        vehiculo: datos.vehiculo,
                        servicio: datos.nombre,
                        mecanico: datos.mecanico,
                        fecha: new Date().toISOString().slice(0, 10),
                        observaciones: datos.descripcion || "Servicio finalizado."
                    })
                });
            }

            mostrarMensaje("Registro actualizado correctamente.");

        } else {
            await consultarAPI(configuracion.endpoint, {
                method: "POST",
                body: JSON.stringify(datos)
            });

            mostrarMensaje("Registro creado correctamente.");
        }

        idEditando = null;
        $("moduleFormContainer").innerHTML = "";

        await cargarRegistros();

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible guardar el registro.");
    }
}

// ELIMINAR O DESACTIVAR REGISTROS :)

async function eliminarRegistro(id) {
    if (!confirm("¿Estás seguro de realizar esta operación?")) return;

    try {
        const configuracion = configuraciones[moduloActual];

        if (
            moduloActual === "users" &&
            String(id) === String(usuarioActual.id)
        ) {
            mostrarMensaje("No puedes desactivar tu propia cuenta.");
            return;
        }

        if (moduloActual === "users") {
            const usuario = await consultarAPI(
                `usuarios/${encodeURIComponent(id)}`
            );

            await consultarAPI(
                `usuarios/${encodeURIComponent(id)}`,
                {
                    method: "PATCH",
                    body: JSON.stringify({ activo: false })
                }
            );

            mostrarMensaje(`Cuenta de ${usuario.nombre} desactivada.`);

        } else {
            await consultarAPI(
                `${configuracion.endpoint}/${encodeURIComponent(id)}`,
                { method: "DELETE" }
            );

            mostrarMensaje("Registro eliminado correctamente.");
        }

        await cargarRegistros();

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible realizar la operación.");
    }
}

// CERRAR SESIÓN --- :)
function cerrarSesion() {
    localStorage.removeItem("UsuarioActual");
    localStorage.removeItem("TokenSesion");
    sessionStorage.removeItem("ModuloActual");

    usuarioActual = null;
    moduloActual = null;
    idEditando = null;

    document.body.classList.remove(
        "dark-mode",
        "high-contrast",
        "reduce-motion"
    );

    document.documentElement.style.fontSize = "";

    if ($("accessibilityPanel")) {
        $("accessibilityPanel").hidden = true;
    }

    if ($("accessibilityToggle")) {
        $("accessibilityToggle").setAttribute("aria-expanded", "false");
    }

    if ($("welcomeVideo")) {
        $("welcomeVideo").pause();
        $("welcomeVideo").currentTime = 0;
    }

    mostrarInicioSesion();
}

// PREFERENCIAS DE ACCESIBILIDAD --- :)

function obtenerClavePreferencias() {
    return `preferenciasUsuario_${usuarioActual?.id ?? usuarioActual?.correoElectronico ?? "usuario"}`;
}

function obtenerPreferencias() {
    const predeterminadas = {
        tema: "claro",
        fuente: 16,
        contraste: false,
        movimientoReducido: false
    };

    try {
        const guardadas = JSON.parse(
            localStorage.getItem(obtenerClavePreferencias())
        );

        return {
            ...predeterminadas,
            ...(guardadas || {})
        };
    } catch {
        return predeterminadas;
    }
}

function guardarPreferencias(preferencias) {
    localStorage.setItem(
        obtenerClavePreferencias(),
        JSON.stringify(preferencias)
    );
}

function aplicarPreferenciasUsuario() {
    if (!usuarioActual) return;

    const preferencias = obtenerPreferencias();

    document.body.classList.toggle(
        "dark-mode",
        preferencias.tema === "oscuro"
    );

    document.body.classList.toggle(
        "high-contrast",
        preferencias.contraste
    );

    document.body.classList.toggle(
        "reduce-motion",
        preferencias.movimientoReducido
    );

    document.documentElement.style.fontSize =
        `${preferencias.fuente}px`;

    actualizarIconoTema(preferencias.tema);

    // ACTUALIZAR EL ESTADO VISUAL DE LOS BOTONES
    const estados = {
        contrastToggle: preferencias.contraste,
        motionToggle: preferencias.movimientoReducido
    };

    Object.entries(estados).forEach(([id, activo]) => {
        $(id)?.setAttribute("aria-pressed", String(activo));
    });
}

function actualizarIconoTema(tema) {
    if (!$("themeToggle")) return;

    $("themeToggle").innerHTML = tema === "oscuro"
        ? '<i class="bi bi-sun" aria-hidden="true"></i>'
        : '<i class="bi bi-moon" aria-hidden="true"></i>';
}

function cambiarPreferencia(propiedad, valor) {
    const preferencias = obtenerPreferencias();

    preferencias[propiedad] = valor;

    guardarPreferencias(preferencias);
    aplicarPreferenciasUsuario();
}

// EVENTOS DE ACCESIBILIDAD --- :)

function configurarAccesibilidad() {

    // ABRIR Y CERRAR EL PANEL
    $("accessibilityToggle")?.addEventListener("click", () => {
        const panel = $("accessibilityPanel");

        if (!panel) return;

        panel.hidden = !panel.hidden;

        $("accessibilityToggle").setAttribute(
            "aria-expanded",
            String(!panel.hidden)
        );
    });

    // AUMENTAR TAMAÑO DE LETRA
    $("increaseFont")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "fuente",
            Math.min(preferencias.fuente + 1, 22)
        );
    });

    // DISMINUIR TAMAÑO DE LETRA
    $("decreaseFont")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "fuente",
            Math.max(preferencias.fuente - 1, 13)
        );
    });

    // RESTABLECER TAMAÑO ORIGINAL
    $("resetFont")?.addEventListener("click", () => {
        cambiarPreferencia("fuente", 16);
        mostrarMensaje("Tamaño de letra restablecido.");
    });

    // ACTIVAR O DESACTIVAR ALTO CONTRASTE 
    $("contrastToggle")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "contraste",
            !preferencias.contraste
        );
    });

    // ACTIVAR O DESACTIVAR REDUCCION DE ANIMACIONES
    $("motionToggle")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "movimientoReducido",
            !preferencias.movimientoReducido
        );
    });

    // CAMBIAR TEMA CLARO U OSCURO
    $("themeToggle")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "tema",
            preferencias.tema === "oscuro" ? "claro" : "oscuro"
        );
    });
}

// FECHA
function actualizarFecha() {
    if (!$("todayDate")) return;

    $("todayDate").textContent = new Date().toLocaleDateString("es-CO", {
        weekday: "long",
        day: "numeric",
        month: "long",
        year: "numeric"
    });
}

async function cargarProximaCita() {
    const contenedor = $("nextAppointmentInfo");

    if (!contenedor || !usuarioActual) return;

    try {
        const citas = await consultarAPI("citas");

        const nombreCompleto =
            `${usuarioActual.nombre} ${usuarioActual.apellido}`.trim();

        const ahora = new Date();

        const proximasCitas = citas
            .filter(cita => {
                const fechaHora = new Date(`${cita.fecha}T${cita.hora}`);

                return (
                    cita.cliente === nombreCompleto &&
                    cita.estado === "Confirmada" &&
                    fechaHora >= ahora
                );
            })
            .sort((a, b) => {
                const fechaA = new Date(`${a.fecha}T${a.hora}`);
                const fechaB = new Date(`${b.fecha}T${b.hora}`);

                return fechaA - fechaB;
            });

        if (proximasCitas.length === 0) {
            contenedor.innerHTML = `
                <p>No tienes citas próximas programadas.</p>
            `;
            return;
        }

        const cita = proximasCitas[0];

        contenedor.innerHTML = `
            <p><strong>Servicio:</strong> ${escaparHTML(cita.servicio)}</p>
            <p><strong>Vehículo:</strong> ${escaparHTML(cita.vehiculo)}</p>
            <p><strong>Fecha:</strong> ${escaparHTML(cita.fecha)}</p>
            <p><strong>Hora:</strong> ${escaparHTML(cita.hora)}</p>
            <p><strong>Estado:</strong> ${escaparHTML(cita.estado)}</p>
        `;

    } catch (error) {
        contenedor.innerHTML = `
            <p>No fue posible consultar tus citas.</p>
        `;

        console.error("Error al cargar próxima cita:", error);
    }
}

// SEGUIMIENTO DEL VEHÍCULO DEL CLIENTE
async function cargarSeguimientoVehiculo() {
    const contenedor = $("vehicleTrackingInfo");

    if (!contenedor || !usuarioActual) return;

    try {
        const servicios = await consultarAPI("servicios");

        const nombreCompleto =
            `${usuarioActual.nombre} ${usuarioActual.apellido}`.trim();

        const serviciosCliente = servicios
            .filter(servicio => servicio.cliente === nombreCompleto)
            .sort((a, b) => Number(b.id) - Number(a.id));

        if (serviciosCliente.length === 0) {
            contenedor.innerHTML = `
                <p>No tienes servicios registrados actualmente.</p>
            `;
            return;
        }

        const servicio = serviciosCliente[0];

        contenedor.innerHTML = `
            <p><strong>Vehículo:</strong>
                ${escaparHTML(servicio.vehiculo)}</p>

            <p><strong>Servicio:</strong>
                ${escaparHTML(servicio.nombre)}</p>

            <p><strong>Mecánico:</strong>
                ${escaparHTML(servicio.mecanico)}</p>

            <p><strong>Fecha de ingreso:</strong>
                ${escaparHTML(servicio.fechaInicio)}</p>

            <p><strong>Estado:</strong>
                ${escaparHTML(servicio.estado)}</p>
        `;

    } catch (error) {
        contenedor.innerHTML = `
            <p>No fue posible consultar el seguimiento de tu vehículo.</p>
        `;

        console.error("Error al cargar seguimiento:", error);
    }
}

// VENTANA DEL COMERCIAL RIDE MOTORS
const openWelcomeVideo = document.getElementById("openWelcomeVideo");
const closeWelcomeVideo = document.getElementById("closeWelcomeVideo");
const welcomeVideoModal = document.getElementById("welcomeVideoModal");
const welcomeVideo = document.getElementById("welcomeVideo");

// ABRIR COMERCIAL
if (openWelcomeVideo && welcomeVideoModal) {
    openWelcomeVideo.addEventListener("click", () => {
        welcomeVideoModal.showModal();
        welcomeVideo.play();
    });
}

// CERRAR COMERCIAL
if (closeWelcomeVideo && welcomeVideoModal) {
    closeWelcomeVideo.addEventListener("click", () => {
        welcomeVideo.pause();
        welcomeVideo.currentTime = 0;
        welcomeVideoModal.close();
    });
}

// CERRAR AL PULSAR FUERA DE LA VENTANA
if (welcomeVideoModal) {
    welcomeVideoModal.addEventListener("click", (event) => {
        if (event.target === welcomeVideoModal) {
            welcomeVideo.pause();
            welcomeVideo.currentTime = 0;
            welcomeVideoModal.close();
        }
    });
}


// VENTANAS DE POLÍTICAS Y TÉRMINOS --- :)

// POLÍTICA DE DATOS PERSONALES
const privacyModal = $("privacyPolicyModal");
const openPrivacyPolicy = $("openPrivacyPolicy");
const closePrivacyPolicy = $("closePrivacyPolicy");
const acceptPrivacyClose = $("acceptPrivacyClose");

// TÉRMINOS Y CONDICIONES
const termsModal = $("termsModal");
const openTerms = $("openTerms");
const closeTerms = $("closeTerms");
const acceptTermsClose = $("acceptTermsClose");

// ABRIR POLÍTICA DE DATOS
openPrivacyPolicy?.addEventListener("click", () => {
    privacyModal?.showModal();
});

// CERRAR POLÍTICA DE DATOS
closePrivacyPolicy?.addEventListener("click", () => {
    privacyModal?.close();
});

acceptPrivacyClose?.addEventListener("click", () => {
    privacyModal?.close();
});

// ABRIR TÉRMINOS Y CONDICIONES
openTerms?.addEventListener("click", () => {
    termsModal?.showModal();
});

// CERRAR TÉRMINOS Y CONDICIONES
closeTerms?.addEventListener("click", () => {
    termsModal?.close();
});

acceptTermsClose?.addEventListener("click", () => {
    termsModal?.close();
});

// CERRAR LAS VENTANAS AL HACER CLIC FUERA
[privacyModal, termsModal].forEach(modal => {

    modal?.addEventListener("click", evento => {

        if (evento.target === modal) {
            modal.close();
        }

    });

});

