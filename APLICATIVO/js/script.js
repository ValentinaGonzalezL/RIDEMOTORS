// RIDE MOTORS - SISTEMA DE GESTIÓN

const API_URL = "http://localhost:3000";

let usuarioActual = null;
let idEditando = null;
let moduloActual = null;

const $ = id => document.getElementById(id);

// CONFIGURACIÓN DE LOS MÓDULOS

const configuraciones = {
    users: {
        titulo: "Usuarios",
        endpoint: "usuarios",
        columnas: ["nombre", "apellido", "correoElectronico", "telefono", "tipoUsuario", "activo"],
        campos: [
            ["nombre", "Nombres", "text"],
            ["apellido", "Apellidos", "text"],
            ["tipoDocumento", "Tipo de documento", "select", ["CC", "CE", "TI", "PPT", "Pasaporte"]],
            ["numeroDocumento", "Número de documento", "text"],
            ["correoElectronico", "Correo electrónico", "email"],
            ["telefono", "Teléfono", "tel"],
            ["contrasena", "Contraseña", "password"],
            ["tipoUsuario", "Rol", "select", ["Administrador", "Mecánico", "Cliente"]]
        ]
    },

    customers: {
        titulo: "Clientes",
        endpoint: "usuarios",
        columnas: ["nombre", "apellido", "numeroDocumento", "correoElectronico", "telefono"],
        campos: [
            ["nombre", "Nombres", "text"],
            ["apellido", "Apellidos", "text"],
            ["tipoDocumento", "Tipo de documento", "select", ["CC", "CE", "TI", "PPT", "Pasaporte"]],
            ["numeroDocumento", "Número de documento", "text"],
            ["correoElectronico", "Correo electrónico", "email"],
            ["telefono", "Teléfono", "tel"]
        ]
    },

    vehicles: {
        titulo: "Vehículos",
        endpoint: "vehiculos",
        columnas: ["placa", "marca", "modelo", "año", "tipo", "propietario"],
        campos: [
            ["placa", "Placa", "text"],
            ["marca", "Marca", "text"],
            ["modelo", "Modelo", "text"],
            ["año", "Año", "number"],
            ["tipo", "Tipo de vehículo", "select", ["Moto", "Carro", "Bicicleta", "Otro"]],
            ["propietario", "Nombre del propietario", "text"],
            ["documentoPropietario", "Documento del propietario", "text"]
        ]
    },

    appointments: {
        titulo: "Citas",
        endpoint: "citas",
        columnas: ["cliente", "vehiculo", "servicio", "fecha", "hora", "mecanico", "estado"],
        campos: [
            ["cliente", "Cliente", "text"],
            ["vehiculo", "Vehículo", "text"],
            ["servicio", "Servicio solicitado", "text"],
            ["fecha", "Fecha", "date"],
            ["hora", "Hora", "time"],
            ["mecanico", "Mecánico asignado", "text"],
            ["estado", "Estado", "select", ["Pendiente", "Confirmada", "En proceso", "Finalizada", "Cancelada"]]
        ]
    },

    services: {
        titulo: "Servicios",
        endpoint: "servicios",
        columnas: ["nombre", "cliente", "vehiculo", "mecanico", "fechaInicio", "estado", "valor"],
        campos: [
            ["nombre", "Nombre del servicio", "text"],
            ["descripcion", "Descripción", "textarea"],
            ["cliente", "Cliente", "text"],
            ["vehiculo", "Vehículo", "text"],
            ["mecanico", "Mecánico", "text"],
            ["fechaInicio", "Fecha de inicio", "date"],
            ["estado", "Estado", "select", ["Pendiente", "En proceso", "Finalizado"]],
            ["valor", "Valor del servicio", "number"]
        ]
    },

    history: {
        titulo: "Historial",
        endpoint: "historial",
        columnas: ["cliente", "vehiculo", "servicio", "mecanico", "fecha", "descripcion"],
        campos: [],
        soloLectura: true
    }
};

const modulosPorRol = {
    Administrador: ["users", "customers", "vehicles", "appointments", "services", "history"],
    Mecánico: ["appointments", "vehicles", "services", "history"],
    Cliente: ["vehicles", "appointments", "services", "history"]
};

const nombresCliente = {
    vehicles: "Mis vehículos",
    appointments: "Mis citas",
    services: "Mis servicios",
    history: "Reportes"
};

const descripcionesCliente = {
    vehicles: "Consulta y administra tus vehículos",
    appointments: "Solicita y consulta tus citas",
    services: "Revisa tus servicios",
    history: "Consulta tu historial"
};

// CONEXIÓN CON JSON SERVER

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

function obtenerNombreCompleto(usuario = usuarioActual) {
    return `${usuario?.nombre || ""} ${usuario?.apellido || ""}`.trim();
}

function esMismoNombre(a, b) {
    return String(a || "").trim().toLowerCase() ===
           String(b || "").trim().toLowerCase();
}

function esPropietario(registro) {
    if (!usuarioActual) return false;

    return (
        esMismoNombre(registro.propietario, obtenerNombreCompleto()) ||
        String(registro.documentoPropietario || "") ===
        String(usuarioActual.numeroDocumento || "")
    );
}

function esMecanicoAsignado(registro) {
    return esMismoNombre(registro.mecanico, obtenerNombreCompleto());
}

function esClientePropietario(registro) {
    return esMismoNombre(registro.cliente, obtenerNombreCompleto());
}

// INICIO DE LA APLICACIÓN

document.addEventListener("DOMContentLoaded", () => {
    const usuarioGuardado = localStorage.getItem("UsuarioActual");
    const tokenGuardado = localStorage.getItem("TokenSesion");

    if (usuarioGuardado && tokenGuardado) {
        try {
            const datosToken = JSON.parse(
                decodeURIComponent(escape(atob(tokenGuardado)))
            );

            if (
                !datosToken.vence ||
                datosToken.vence < Date.now()
            ) {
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

// LOGIN Y REGISTRO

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

// MENSAJES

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

// PERMISOS

function obtenerModulosPermitidos() {
    if (!usuarioActual) return [];

    return modulosPorRol[usuarioActual.tipoUsuario] || [];
}

function puedeCrear() {
    const rol = usuarioActual?.tipoUsuario;

    if (rol === "Administrador") {
        return moduloActual !== "history";
    }

    if (rol === "Cliente") {
        return ["vehicles", "appointments"].includes(moduloActual);
    }

    return false;
}

function puedeEditar(registro) {
    const rol = usuarioActual?.tipoUsuario;

    if (rol === "Administrador") {
        return moduloActual !== "history";
    }

    if (rol === "Cliente") {
        return moduloActual === "vehicles" && esPropietario(registro);
    }

    if (rol === "Mecánico") {
        return moduloActual === "services" && esMecanicoAsignado(registro);
    }

    return false;
}

function puedeEliminar(registro) {
    const rol = usuarioActual?.tipoUsuario;

    if (rol === "Administrador") {
        return moduloActual !== "history";
    }

    if (rol === "Cliente") {
        return moduloActual === "vehicles" && esPropietario(registro);
    }

    return false;
}

function puedeCancelarCita(registro) {
    return (
        usuarioActual?.tipoUsuario === "Cliente" &&
        moduloActual === "appointments" &&
        esClientePropietario(registro) &&
        registro.estado === "Pendiente"
    );
}

function esModuloSoloLectura() {
    return !puedeCrear();
}

// CONFIGURAR NAVEGACIÓN

function configurarNavegacion() {
    if (!usuarioActual) return;

    const rol = usuarioActual.tipoUsuario;
    const permitidas = obtenerModulosPermitidos();

    const botonConocenos = $("aboutButton");

    if (botonConocenos) {
        botonConocenos.hidden = rol !== "Cliente";
    }

    if ($("navigation")) {
        $("navigation").hidden = true;
    }

    document.querySelectorAll("#moduleCards [data-page]").forEach(tarjeta => {
        const modulo = tarjeta.dataset.page;
        const permitido = permitidas.includes(modulo);

        tarjeta.hidden = !permitido;

        if (!permitido) return;

        const titulo = tarjeta.querySelector("strong");
        const descripcion = tarjeta.querySelector("small");

        if (rol === "Cliente") {
            if (titulo) {
                titulo.textContent =
                    nombresCliente[modulo] || configuraciones[modulo].titulo;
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

    if ($("statsGrid")) {
        $("statsGrid").hidden = true;
    }

    const tarjetasContenido = document.querySelectorAll(
        "#dashboardContent > .content-card"
    );

    if (tarjetasContenido[0]) {
        tarjetasContenido[0].hidden = true;
    }

    if (tarjetasContenido[1]) {
        tarjetasContenido[1].hidden = false;
    }

    const botonNuevaCita = document.querySelector(
        '[data-action="new-appointment"]'
    );

    if (botonNuevaCita) {
        botonNuevaCita.hidden = rol === "Mecánico";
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

// PANEL PRINCIPAL

function mostrarPanel() {
    $("loginModal").hidden = true;
    $("loginModal").style.display = "none";

    $("app-container").hidden = false;
    $("app-container").style.display = "flex";

    if ($("navigation")) {
        $("navigation").hidden = true;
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

    if (usuarioActual.tipoUsuario === "Cliente") {
        cargarProximaCita();
        cargarSeguimientoVehiculo();
    }

    window.scrollTo(0, 0);
}

function actualizarInformacionUsuario() {
    if (!usuarioActual) return;

    const nombre = usuarioActual.nombre || "";
    const apellido = usuarioActual.apellido || "";

    const iniciales = (
        nombre.charAt(0) + apellido.charAt(0)
    ).toUpperCase();

    $("topName").textContent = nombre;
    $("topAvatar").textContent = iniciales || "RM";
    $("profileRole").textContent = usuarioActual.tipoUsuario;

    const saludo = `¡Bienvenido, ${nombre}!`;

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

// NAVEGACIÓN ENTRE MÓDULOS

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

function regresarAlInicio() {
    moduloActual = null;
    idEditando = null;

    $("moduleContent").classList.add("d-none");
    $("dashboardContent").classList.remove("d-none");
    $("aboutContent")?.classList.add("d-none");

    mostrarActividadReciente();

    if (usuarioActual?.tipoUsuario === "Cliente") {
        cargarProximaCita();
        cargarSeguimientoVehiculo();
    }

    window.scrollTo({
        top: 0,
        behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
    });
}

// PÁGINA CONÓCENOS

function abrirConocenos() {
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

// EVENTOS GENERALES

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
            if (!["Cliente", "Administrador"].includes(usuarioActual?.tipoUsuario)) {
                mostrarMensaje("No tienes permiso para solicitar citas.");
                return;
            }

            abrirModulo("appointments");
            setTimeout(() => mostrarFormulario(), 150);
        }
    });

    $("showPassword")?.addEventListener("click", () => {
        const campo = $("loginPassword");
        const icono = document.querySelector("#showPassword i");

        campo.type = campo.type === "password" ? "text" : "password";

        icono?.classList.toggle("bi-eye");
        icono?.classList.toggle("bi-eye-slash");
    });

    $("aboutButton")?.addEventListener("click", abrirConocenos);
    $("backFromAbout")?.addEventListener("click", regresarAlInicio);

    $("logoutBtn")?.addEventListener("click", () => {
        cerrarSesion();
        mostrarMensaje("Sesión cerrada correctamente.");
    });

    configurarAccesibilidad();
}

// REGISTRO DE CLIENTES

$("registerForm")?.addEventListener("submit", async evento => {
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

    if (!$("acceptPrivacy")?.checked) {
        mostrarMensaje("Debes aceptar la política de datos y los términos.");
        return;
    }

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
            String(u.correoElectronico).toLowerCase() === usuario.correoElectronico
        )) {
            mostrarMensaje("Este correo ya está registrado.");
            return;
        }

        if (usuarios.some(u =>
            String(u.numeroDocumento) === usuario.numeroDocumento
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

// INICIO DE SESIÓN

$("loginForm")?.addEventListener("submit", async evento => {
    evento.preventDefault();

    const correo = $("loginName").value.trim().toLowerCase();
    const contrasena = $("loginPassword").value;

    try {
        const usuarios = await consultarAPI(
            `usuarios?correoElectronico=${encodeURIComponent(correo)}`
        );

        const usuario = usuarios.find(u =>
            String(u.correoElectronico).toLowerCase() === correo &&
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
            tipoDocumento: usuario.tipoDocumento,
            numeroDocumento: usuario.numeroDocumento,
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

// ABRIR MÓDULOS

async function abrirModulo(modulo) {
    const configuracion = configuraciones[modulo];

    if (!configuracion || !usuarioActual) return;

    if (!obtenerModulosPermitidos().includes(modulo)) {
        mostrarMensaje("No tienes permiso para acceder a este módulo.");
        return;
    }

    moduloActual = modulo;
    idEditando = null;

    sessionStorage.setItem("ModuloActual", modulo);

    const titulo = usuarioActual.tipoUsuario === "Cliente"
        ? nombresCliente[modulo] || configuracion.titulo
        : configuracion.titulo;

    const puedeAgregar = puedeCrear();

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

                ${puedeAgregar ? `
                    <button class="btn btn-main" id="addRecord" type="button">
                        <i class="bi bi-plus-lg" aria-hidden="true"></i>
                        ${modulo === "appointments" && usuarioActual.tipoUsuario === "Cliente"
                            ? "Solicitar cita"
                            : "Nuevo registro"}
                    </button>
                ` : ""}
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

    $("moduleContent").classList.remove("d-none");
    $("dashboardContent").classList.add("d-none");
    $("aboutContent")?.classList.add("d-none");

    $("backHome").addEventListener("click", regresarAlInicio);

    $("addRecord")?.addEventListener("click", () => {
        mostrarFormulario();
    });

    await cargarRegistros();

    window.scrollTo(0, 0);
}

// FILTRAR REGISTROS SEGÚN EL ROL

async function filtrarRegistrosPorRol(registros) {
    const rol = usuarioActual.tipoUsuario;
    const nombreCompleto = obtenerNombreCompleto();

    if (rol === "Administrador") {
        return registros;
    }

    if (rol === "Cliente") {
        if (moduloActual === "vehicles") {
            return registros.filter(esPropietario);
        }

        if (["appointments", "services", "history"].includes(moduloActual)) {
            return registros.filter(esClientePropietario);
        }
    }

    if (rol === "Mecánico") {
        if (moduloActual === "appointments") {
            return registros.filter(esMecanicoAsignado);
        }

        if (moduloActual === "services") {
            return registros.filter(esMecanicoAsignado);
        }

        if (moduloActual === "history") {
            return registros.filter(r => esMismoNombre(r.mecanico, nombreCompleto));
        }

        if (moduloActual === "vehicles") {
            const citas = await consultarAPI("citas");
            const servicios = await consultarAPI("servicios");

            const placasRelacionadas = new Set();

            citas.filter(esMecanicoAsignado).forEach(cita => {
                placasRelacionadas.add(String(cita.vehiculo || "").split(" - ")[0]);
            });

            servicios.filter(esMecanicoAsignado).forEach(servicio => {
                placasRelacionadas.add(String(servicio.vehiculo || "").split(" - ")[0]);
            });

            return registros.filter(vehiculo =>
                placasRelacionadas.has(String(vehiculo.placa))
            );
        }
    }

    return [];
}

// CARGAR REGISTROS

async function cargarRegistros() {
    const configuracion = configuraciones[moduloActual];

    if (!configuracion) return;

    try {
        let registros = await consultarAPI(configuracion.endpoint);

        if (moduloActual === "customers") {
            registros = registros.filter(u => u.tipoUsuario === "Cliente");
        }

        registros = await filtrarRegistrosPorRol(registros);

        const columnas = configuracion.columnas;
        const tieneAcciones = registros.some(registro =>
            puedeEditar(registro) ||
            puedeEliminar(registro) ||
            puedeCancelarCita(registro)
        );

        $("moduleHead").innerHTML = `
            <tr>
                ${columnas.map(columna => `
                    <th scope="col">
                        ${escaparHTML(
                            columna === "descripcion"
                                ? "Observaciones"
                                : columna.replace(/([A-Z])/g, " $1")
                        )}
                    </th>
                `).join("")}
                ${tieneAcciones ? "<th scope='col'>ACCIONES</th>" : ""}
            </tr>
        `;

        $("moduleBody").innerHTML = registros.length
            ? registros.map(registro => {
                const editar = puedeEditar(registro);
                const eliminar = puedeEliminar(registro);
                const cancelar = puedeCancelarCita(registro);
                const acciones = editar || eliminar || cancelar;

                return `
                    <tr>
                        ${columnas.map(columna => `
                            <td>${escaparHTML(registro[columna] ?? "-")}</td>
                        `).join("")}

                        ${tieneAcciones ? `
                            <td class="text-nowrap">
                                ${editar ? `
                                    <button
                                        class="btn btn-sm btn-outline-primary me-1"
                                        data-edit="${escaparHTML(registro.id)}"
                                        type="button"
                                        aria-label="Editar registro">
                                        <i class="bi bi-pencil" aria-hidden="true"></i>
                                    </button>
                                ` : ""}

                                ${eliminar ? `
                                    <button
                                        class="btn btn-sm btn-outline-danger me-1"
                                        data-delete="${escaparHTML(registro.id)}"
                                        type="button"
                                        aria-label="Eliminar registro">
                                        <i class="bi bi-trash" aria-hidden="true"></i>
                                    </button>
                                ` : ""}

                                ${cancelar ? `
                                    <button
                                        class="btn btn-sm btn-outline-danger"
                                        data-cancel="${escaparHTML(registro.id)}"
                                        type="button">
                                        Cancelar cita
                                    </button>
                                ` : ""}
                            </td>
                        ` : ""}
                    </tr>
                `;
            }).join("")
            : `<tr>
                <td colspan="${columnas.length + (tieneAcciones ? 1 : 0)}"
                    class="text-center py-4">
                    No hay registros disponibles.
                </td>
            </tr>`;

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

        $("moduleBody").querySelectorAll("[data-cancel]").forEach(boton => {
            boton.addEventListener("click", () => {
                cancelarCita(boton.dataset.cancel);
            });
        });

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible consultar los registros.");
    }
}

// CAMPOS DINÁMICOS SEGÚN EL ROL

async function obtenerCamposFormulario(registro = {}) {
    const rol = usuarioActual.tipoUsuario;

    if (moduloActual === "appointments" && rol === "Cliente") {
        const vehiculos = await consultarAPI("vehiculos");
        const propios = vehiculos.filter(esPropietario);

        if (propios.length === 0) {
            mostrarMensaje("Primero debes registrar un vehículo.");
            return [];
        }

        return [
            ["vehiculo", "Selecciona tu vehículo", "select",
                propios.map(v => `${v.placa} - ${v.marca} ${v.modelo}`)],
            ["servicio", "Servicio solicitado", "text"],
            ["fecha", "Fecha", "date"],
            ["hora", "Hora", "time"]
        ];
    }

    if (moduloActual === "vehicles" && rol === "Cliente") {
        return [
            ["placa", "Placa", "text"],
            ["marca", "Marca", "text"],
            ["modelo", "Modelo", "text"],
            ["año", "Año", "number"],
            ["tipo", "Tipo de vehículo", "select", ["Moto", "Carro", "Bicicleta", "Otro"]]
        ];
    }

    if (moduloActual === "services" && rol === "Mecánico") {
        return [
            ["estado", "Estado del servicio", "select", ["Pendiente", "En proceso", "Finalizado"]],
            ["observaciones", "Observaciones del trabajo", "textarea"]
        ];
    }

    return configuraciones[moduloActual].campos;
}

// MOSTRAR FORMULARIO

async function mostrarFormulario(registro = {}) {
    const configuracion = configuraciones[moduloActual];

    if (!configuracion) return;

    if (registro.id && !puedeEditar(registro)) {
        mostrarMensaje("No tienes permiso para editar este registro.");
        return;
    }

    if (!registro.id && !puedeCrear()) {
        mostrarMensaje("No tienes permiso para crear registros.");
        return;
    }

    idEditando = registro.id ?? null;

    const campos = await obtenerCamposFormulario(registro);

    if (!campos || campos.length === 0) return;

    const camposHTML = campos.map(campo => {
        const [nombre, etiqueta, tipo, opciones] = campo;
        const valor = registro[nombre] ?? "";
        const idCampo = `campo-${nombre}`;

        if (tipo === "select") {
            return `
                <fieldset class="col-md-6 mb-3">
                    <label class="form-label" for="${idCampo}">
                        ${escaparHTML(etiqueta)}
                    </label>

                    <select class="form-select" id="${idCampo}"
                        name="${nombre}" required>
                        <option value="">Seleccionar</option>
                        ${opciones.map(opcion => `
                            <option value="${escaparHTML(opcion)}"
                                ${valor === opcion ? "selected" : ""}>
                                ${escaparHTML(opcion)}
                            </option>
                        `).join("")}
                    </select>
                </fieldset>
            `;
        }

        if (tipo === "textarea") {
            return `
                <fieldset class="col-12 mb-3">
                    <label class="form-label" for="${idCampo}">
                        ${escaparHTML(etiqueta)}
                    </label>
                    <textarea class="form-control" id="${idCampo}"
                        name="${nombre}" rows="3">${escaparHTML(valor)}</textarea>
                </fieldset>
            `;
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
            </fieldset>
        `;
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
        </form>
    `;

    $("cancelForm").addEventListener("click", () => {
        $("moduleFormContainer").innerHTML = "";
        idEditando = null;
    });

    $("recordForm").addEventListener("submit", guardarRegistro);

    $("moduleFormContainer").scrollIntoView({
        behavior: obtenerPreferencias().movimientoReducido ? "auto" : "smooth"
    });
}

// EDITAR REGISTRO

async function editarRegistro(id) {
    try {
        const configuracion = configuraciones[moduloActual];

        const registro = await consultarAPI(
            `${configuracion.endpoint}/${encodeURIComponent(id)}`
        );

        if (!puedeEditar(registro)) {
            mostrarMensaje("No tienes permiso para editar este registro.");
            return;
        }

        await mostrarFormulario(registro);

    } catch (error) {
        console.error(error);
        mostrarMensaje("No se pudo abrir el registro.");
    }
}

// GUARDAR REGISTROS

async function guardarRegistro(evento) {
    evento.preventDefault();

    const configuracion = configuraciones[moduloActual];

    if (!configuracion) return;

    const datosFormulario = new FormData(evento.target);
    const datos = Object.fromEntries(datosFormulario.entries());

    try {
        let registroAnterior = null;

        if (idEditando) {
            registroAnterior = await consultarAPI(
                `${configuracion.endpoint}/${encodeURIComponent(idEditando)}`
            );

            if (!puedeEditar(registroAnterior)) {
                mostrarMensaje("No tienes permiso para modificar este registro.");
                return;
            }
        } else if (!puedeCrear()) {
            mostrarMensaje("No tienes permiso para crear registros.");
            return;
        }

        // USUARIOS
        if (moduloActual === "users") {
            if (!datos.contrasena && idEditando) {
                datos.contrasena = registroAnterior.contrasena;
            }

            if (!datos.contrasena || datos.contrasena.length < 8) {
                mostrarMensaje("La contraseña debe tener mínimo 8 caracteres.");
                return;
            }

            datos.activo = registroAnterior?.activo ?? true;
        }

        // CLIENTES
        if (moduloActual === "customers") {
            datos.tipoUsuario = "Cliente";
            datos.activo = registroAnterior?.activo ?? true;

            if (!datos.contrasena && registroAnterior) {
                datos.contrasena = registroAnterior.contrasena;
            }
        }

        // VEHÍCULOS
        if (moduloActual === "vehicles") {
            if (usuarioActual.tipoUsuario === "Cliente") {
                datos.propietario = obtenerNombreCompleto();
                datos.documentoPropietario = usuarioActual.numeroDocumento;
            }
        }

        // CITAS SOLICITADAS POR CLIENTES
        if (moduloActual === "appointments" &&
            usuarioActual.tipoUsuario === "Cliente") {

            datos.cliente = obtenerNombreCompleto();
            datos.mecanico = "";
            datos.estado = "Pendiente";
        }

        // SERVICIOS ACTUALIZADOS POR MECÁNICOS
        if (moduloActual === "services" &&
            usuarioActual.tipoUsuario === "Mecánico") {

            const camposPermitidos = ["estado", "observaciones"];

            if (Object.keys(datos).some(campo => !camposPermitidos.includes(campo))) {
                mostrarMensaje("Solo puedes actualizar el estado y las observaciones.");
                return;
            }

            if (!esMecanicoAsignado(registroAnterior)) {
                mostrarMensaje("Este servicio no está asignado a tu cuenta.");
                return;
            }
        }

        let registroGuardado;

        if (idEditando) {
            const datosFinales = {
                ...registroAnterior,
                ...datos
            };

            registroGuardado = await consultarAPI(
                `${configuracion.endpoint}/${encodeURIComponent(idEditando)}`,
                {
                    method: "PUT",
                    body: JSON.stringify(datosFinales)
                }
            );

            mostrarMensaje("Registro actualizado correctamente.");

        } else {
            registroGuardado = await consultarAPI(configuracion.endpoint, {
                method: "POST",
                body: JSON.stringify(datos)
            });

            mostrarMensaje("Registro creado correctamente.");
        }

        // CREAR HISTORIAL AL FINALIZAR UN SERVICIO
        if (
            moduloActual === "services" &&
            datos.estado === "Finalizado" &&
            registroAnterior?.estado !== "Finalizado"
        ) {
            await crearRegistroHistorial(registroGuardado);
        }

        // SI SE CREA UN SERVICIO YA FINALIZADO
        if (
            moduloActual === "services" &&
            !idEditando &&
            datos.estado === "Finalizado"
        ) {
            await crearRegistroHistorial(registroGuardado);
        }

        idEditando = null;
        $("moduleFormContainer").innerHTML = "";

        await cargarRegistros();

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible guardar el registro.");
    }
}

// GENERAR HISTORIAL

async function crearRegistroHistorial(servicio) {
    const historial = await consultarAPI("historial");

    const yaExiste = historial.some(registro =>
        String(registro.servicioId) === String(servicio.id)
    );

    if (yaExiste) return;

    await consultarAPI("historial", {
        method: "POST",
        body: JSON.stringify({
            servicioId: servicio.id,
            cliente: servicio.cliente,
            vehiculo: servicio.vehiculo,
            servicio: servicio.nombre,
            mecanico: servicio.mecanico,
            fecha: new Date().toISOString().slice(0, 10),
            descripcion: servicio.observaciones ||
                servicio.descripcion ||
                "Servicio finalizado."
        })
    });
}

// CANCELAR CITA DEL CLIENTE

async function cancelarCita(id) {
    try {
        const cita = await consultarAPI(`citas/${encodeURIComponent(id)}`);

        if (!puedeCancelarCita(cita)) {
            mostrarMensaje("Solo puedes cancelar tus citas pendientes.");
            return;
        }

        if (!confirm("¿Deseas cancelar esta cita?")) return;

        await consultarAPI(`citas/${encodeURIComponent(id)}`, {
            method: "PATCH",
            body: JSON.stringify({ estado: "Cancelada" })
        });

        mostrarMensaje("La cita fue cancelada.");
        await cargarRegistros();

    } catch (error) {
        console.error(error);
        mostrarMensaje("No fue posible cancelar la cita.");
    }
}

// ELIMINAR O DESACTIVAR REGISTROS

async function eliminarRegistro(id) {
    try {
        const configuracion = configuraciones[moduloActual];

        const registro = await consultarAPI(
            `${configuracion.endpoint}/${encodeURIComponent(id)}`
        );

        if (!puedeEliminar(registro)) {
            mostrarMensaje("No tienes permiso para eliminar este registro.");
            return;
        }

        // PROTEGER LA CUENTA DEL ADMINISTRADOR ACTUAL
        if (
            moduloActual === "users" &&
            String(id) === String(usuarioActual.id)
        ) {
            mostrarMensaje("No puedes desactivar tu propia cuenta.");
            return;
        }

        // EVITAR BORRAR VEHÍCULOS CON CITAS O SERVICIOS
        if (moduloActual === "vehicles") {
            const citas = await consultarAPI("citas");
            const servicios = await consultarAPI("servicios");

            const placa = String(registro.placa);

            const tieneCitas = citas.some(cita =>
                String(cita.vehiculo || "").includes(placa) &&
                !["Cancelada", "Finalizada"].includes(cita.estado)
            );

            const tieneServicios = servicios.some(servicio =>
                String(servicio.vehiculo || "").includes(placa) &&
                ["Pendiente", "En proceso"].includes(servicio.estado)
            );

            if (tieneCitas || tieneServicios) {
                mostrarMensaje("No puedes eliminar un vehículo con citas o servicios pendientes.");
                return;
            }
        }

        if (!confirm("¿Estás seguro de realizar esta operación?")) return;

        if (moduloActual === "users") {
            await consultarAPI(`usuarios/${encodeURIComponent(id)}`, {
                method: "PATCH",
                body: JSON.stringify({ activo: false })
            });

            mostrarMensaje(`Cuenta de ${registro.nombre} desactivada.`);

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

// CERRAR SESIÓN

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

// PREFERENCIAS DE ACCESIBILIDAD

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

// EVENTOS DE ACCESIBILIDAD

function configurarAccesibilidad() {
    $("accessibilityToggle")?.addEventListener("click", () => {
        const panel = $("accessibilityPanel");

        if (!panel) return;

        panel.hidden = !panel.hidden;

        $("accessibilityToggle").setAttribute(
            "aria-expanded",
            String(!panel.hidden)
        );
    });

    $("increaseFont")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "fuente",
            Math.min(preferencias.fuente + 1, 22)
        );
    });

    $("decreaseFont")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "fuente",
            Math.max(preferencias.fuente - 1, 13)
        );
    });

    $("resetFont")?.addEventListener("click", () => {
        cambiarPreferencia("fuente", 16);
        mostrarMensaje("Tamaño de letra restablecido.");
    });

    $("contrastToggle")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia("contraste", !preferencias.contraste);
    });

    $("motionToggle")?.addEventListener("click", () => {
        const preferencias = obtenerPreferencias();

        cambiarPreferencia(
            "movimientoReducido",
            !preferencias.movimientoReducido
        );
    });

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

// PRÓXIMA CITA DEL CLIENTE

async function cargarProximaCita() {
    const contenedor = $("nextAppointmentInfo");

    if (!contenedor || !usuarioActual ||
        usuarioActual.tipoUsuario !== "Cliente") return;

    try {
        const citas = await consultarAPI("citas");
        const nombreCompleto = obtenerNombreCompleto();

        const ahora = new Date();

        const proximasCitas = citas
            .filter(cita => {
                const fechaHora = new Date(`${cita.fecha}T${cita.hora}`);

                return (
                    esMismoNombre(cita.cliente, nombreCompleto) &&
                    cita.estado === "Confirmada" &&
                    fechaHora >= ahora
                );
            })
            .sort((a, b) =>
                new Date(`${a.fecha}T${a.hora}`) -
                new Date(`${b.fecha}T${b.hora}`)
            );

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

    if (!contenedor || !usuarioActual ||
        usuarioActual.tipoUsuario !== "Cliente") return;

    try {
        const servicios = await consultarAPI("servicios");
        const nombreCompleto = obtenerNombreCompleto();

        const serviciosCliente = servicios
            .filter(servicio => esMismoNombre(servicio.cliente, nombreCompleto))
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
                ${escaparHTML(servicio.mecanico || "Pendiente de asignación")}</p>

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

const openWelcomeVideo = $("openWelcomeVideo");
const closeWelcomeVideo = $("closeWelcomeVideo");
const welcomeVideoModal = $("welcomeVideoModal");
const welcomeVideo = $("welcomeVideo");

if (openWelcomeVideo && welcomeVideoModal) {
    openWelcomeVideo.addEventListener("click", () => {
        welcomeVideoModal.showModal();
        welcomeVideo.play();
    });
}

if (closeWelcomeVideo && welcomeVideoModal) {
    closeWelcomeVideo.addEventListener("click", () => {
        welcomeVideo.pause();
        welcomeVideo.currentTime = 0;
        welcomeVideoModal.close();
    });
}

if (welcomeVideoModal) {
    welcomeVideoModal.addEventListener("click", evento => {
        if (evento.target === welcomeVideoModal) {
            welcomeVideo.pause();
            welcomeVideo.currentTime = 0;
            welcomeVideoModal.close();
        }
    });
}

// POLÍTICAS Y TÉRMINOS

const privacyModal = $("privacyPolicyModal");
const openPrivacyPolicy = $("openPrivacyPolicy");
const closePrivacyPolicy = $("closePrivacyPolicy");
const acceptPrivacyClose = $("acceptPrivacyClose");

const termsModal = $("termsModal");
const openTerms = $("openTerms");
const closeTerms = $("closeTerms");
const acceptTermsClose = $("acceptTermsClose");

openPrivacyPolicy?.addEventListener("click", () => {
    privacyModal?.showModal();
});

closePrivacyPolicy?.addEventListener("click", () => {
    privacyModal?.close();
});

acceptPrivacyClose?.addEventListener("click", () => {
    privacyModal?.close();
});

openTerms?.addEventListener("click", () => {
    termsModal?.showModal();
});

closeTerms?.addEventListener("click", () => {
    termsModal?.close();
});

acceptTermsClose?.addEventListener("click", () => {
    termsModal?.close();
});

[privacyModal, termsModal].forEach(modal => {
    modal?.addEventListener("click", evento => {
        if (evento.target === modal) {
            modal.close();
        }
    });
});
