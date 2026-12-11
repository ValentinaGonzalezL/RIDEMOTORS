CREATE DATABASE RideMotors;
USE RideMotors;

-- TABLAS RIDE MOTORS

CREATE TABLE Usuarios (idUsuario INT AUTO_INCREMENT PRIMARY KEY,
    Tipo_Usuario ENUM('Administrador', 'Mecanico', 'Cliente') NOT NULL,
    Correo_Electronico VARCHAR(45) NOT NULL UNIQUE,
    Contrasena VARCHAR(100) NOT NULL,
    Tipo_Documento ENUM('C.C', 'C.E', 'PPT', 'Pasaporte') NOT NULL,
    Documento VARCHAR(45) NOT NULL UNIQUE,
    Primer_Nombre VARCHAR(45) NOT NULL,
    Segundo_Nombre VARCHAR(45) NULL,
    Primer_Apellido VARCHAR(45) NOT NULL,
    Segundo_Apellido VARCHAR(45) NULL,
    Telefono VARCHAR(45) NOT NULL);

CREATE TABLE Administradores (idAdministrador INT AUTO_INCREMENT PRIMARY KEY,
    Cargo VARCHAR(45) NOT NULL,
    Usuarios_idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT FK_Administradores_Usuarios FOREIGN KEY (Usuarios_idUsuario) REFERENCES Usuarios(idUsuario));

CREATE TABLE Mecanicos (idMecanico INT AUTO_INCREMENT PRIMARY KEY,
    Especialidad VARCHAR(45) NOT NULL,
    Fecha_Contratacion DATE NOT NULL,
    Usuarios_idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT FK_Mecanicos_Usuarios FOREIGN KEY (Usuarios_idUsuario) REFERENCES Usuarios(idUsuario));

CREATE TABLE Clientes (idCliente INT AUTO_INCREMENT PRIMARY KEY,
    Direccion VARCHAR(45) NOT NULL,
    Usuarios_idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT FK_Clientes_Usuarios FOREIGN KEY (Usuarios_idUsuario) REFERENCES Usuarios(idUsuario));

CREATE TABLE Vehiculos (idVehiculo INT AUTO_INCREMENT PRIMARY KEY,
    Placa VARCHAR(45) NOT NULL UNIQUE,
    Marca VARCHAR(45) NOT NULL,
    Modelo VARCHAR(45) NOT NULL,
    Estado_Actual ENUM('Bueno', 'Regular', 'Critico') NOT NULL,
    Kilometraje INT NOT NULL,
    Anio YEAR NOT NULL,
    Tipo ENUM('Moto', 'Carro', 'Bicicleta') NOT NULL,
    Color VARCHAR(45) NOT NULL,
    Clientes_Usuarios_idUsuario INT NOT NULL,
    CONSTRAINT FK_Vehiculos_Clientes FOREIGN KEY (Clientes_Usuarios_idUsuario) REFERENCES Clientes(Usuarios_idUsuario));

CREATE TABLE Citas (idCita INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Hora DATETIME NOT NULL,
    Estado_Cita ENUM('Programada', 'Completada', 'Cancelada', 'Sin programar') NOT NULL,
    Motivo VARCHAR(100) NOT NULL,
    Clientes_Usuarios_idUsuario INT NOT NULL,
    Vehiculos_idVehiculo INT NOT NULL,
    CONSTRAINT FK_Citas_Clientes FOREIGN KEY (Clientes_Usuarios_idUsuario) REFERENCES Clientes(Usuarios_idUsuario),
    CONSTRAINT FK_Citas_Vehiculos FOREIGN KEY (Vehiculos_idVehiculo) REFERENCES Vehiculos(idVehiculo));

CREATE TABLE Tipo_Servicio (idTipo_Servicio INT AUTO_INCREMENT PRIMARY KEY,
    Nombre_Servicio VARCHAR(45) NOT NULL,
    Descripcion_Servicio VARCHAR(255) NULL);

CREATE TABLE Servicios (idServicio INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Ingreso DATE NOT NULL,
    Estado ENUM('Disponible', 'En espera', 'Inhabilitado') NOT NULL,
    Precio FLOAT NOT NULL,
    Mecanicos_Usuarios_idUsuario INT NOT NULL,
    Citas_idCita INT NOT NULL,
    Tipo_Servicio_idTipo_Servicio INT NOT NULL,
    CONSTRAINT FK_Servicios_Mecanicos FOREIGN KEY (Mecanicos_Usuarios_idUsuario) REFERENCES Mecanicos(Usuarios_idUsuario),
    CONSTRAINT FK_Servicios_Citas FOREIGN KEY (Citas_idCita) REFERENCES Citas(idCita),
    CONSTRAINT FK_Servicios_Tipo_Servicio FOREIGN KEY (Tipo_Servicio_idTipo_Servicio) REFERENCES Tipo_Servicio(idTipo_Servicio));

CREATE TABLE Notificaciones (idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    Mensaje VARCHAR(200) NOT NULL,
    Estado ENUM('Entregado', 'Pendiente', 'Cancelado') NOT NULL,
    Fecha_Envio DATE NOT NULL,
    Clientes_Usuarios_idUsuario INT NOT NULL,
    Servicios_idServicio INT NULL,
    CONSTRAINT FK_Notificaciones_Clientes FOREIGN KEY (Clientes_Usuarios_idUsuario) REFERENCES Clientes(Usuarios_idUsuario),
    CONSTRAINT FK_Notificaciones_Servicios FOREIGN KEY (Servicios_idServicio) REFERENCES Servicios(idServicio));


-- TABLAS AUDITORIAS RIDE MOTORS

CREATE TABLE Auditoria_Usuarios (
    idAuditoria_Usuarios INT AUTO_INCREMENT PRIMARY KEY,
    correo_anterior VARCHAR(45) NULL,
    correo_nuevo VARCHAR(45) NULL,
    documento_anterior VARCHAR(45) NULL,
    documento_nuevo VARCHAR(45) NULL,
    nombre_anterior VARCHAR(45) NULL,
    nombre_nuevo VARCHAR(45) NULL,
    apellido_anterior VARCHAR(45) NULL,
    apellido_nuevo VARCHAR(45) NULL,
    telefono_anterior VARCHAR(45) NULL,
    telefono_nuevo VARCHAR(45) NULL,
    tipo_usuario_anterior VARCHAR(15) NULL,
    tipo_usuario_nuevo VARCHAR(15) NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idUsuario INT NULL
);

CREATE TABLE Auditoria_Clientes (
    idAuditoria_Clientes INT AUTO_INCREMENT PRIMARY KEY,
    direccion_anterior VARCHAR(45) NULL,
    direccion_nuevo VARCHAR(45) NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idCliente INT NULL
);

CREATE TABLE Auditoria_Mecanicos (
    idAuditoria_Mecanicos INT AUTO_INCREMENT PRIMARY KEY,
    especialidad_anterior VARCHAR(45) NULL,
    especialidad_nuevo VARCHAR(45) NULL,
    fecha_contratacion_anterior VARCHAR(45) NULL,
    fecha_contratacion_nuevo VARCHAR(45) NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idMecanico INT NULL
);

CREATE TABLE Auditoria_Vehiculos (
    idAuditoria_Vehiculos INT AUTO_INCREMENT PRIMARY KEY,
    placa_anterior VARCHAR(45) NULL,
    placa_nueva VARCHAR(45) NULL,
    marca_anterior VARCHAR(45) NULL,
    marca_nueva VARCHAR(45) NULL,
    modelo_anterior VARCHAR(45) NULL,
    modelo_nuevo VARCHAR(45) NULL,
    estado_anterior VARCHAR(20) NULL,
    estado_nuevo VARCHAR(20) NULL,
    kilometraje_anterior INT NULL,
    kilometraje_nuevo INT NULL,
    anio_anterior YEAR NULL,
    anio_nuevo YEAR NULL,
    tipo_anterior VARCHAR(20) NULL,
    tipo_nuevo VARCHAR(20) NULL,
    color_anterior VARCHAR(45) NULL,
    color_nuevo VARCHAR(45) NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idVehiculo INT NULL
);

CREATE TABLE Auditoria_Citas (
    idAuditoria_Citas INT AUTO_INCREMENT PRIMARY KEY,
    fecha_hora_anterior DATE NULL,
    fecha_hora_nueva DATE NULL,
    estado_anterior VARCHAR(20) NULL,
    estado_nuevo VARCHAR(20) NULL,
    motivo_anterior VARCHAR(100) NULL,
    motivo_nuevo VARCHAR(100) NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idCita VARCHAR(45) NULL
);

CREATE TABLE Auditoria_Servicios (
    idAuditoria_Servicios INT AUTO_INCREMENT PRIMARY KEY,
    fecha_ingreso_anterior DATE NULL,
    fecha_ingreso_nueva DATE NULL,
    estado_anterior VARCHAR(20) NULL,
    estado_nuevo VARCHAR(20) NULL,
    precio_anterior FLOAT NULL,
    precio_nuevo FLOAT NULL,
    accion VARCHAR(20) NULL,
    cambiado_en DATE NULL,
    usuario_bd VARCHAR(45) NULL,
    idServicio VARCHAR(45) NULL
);


-- INSERTS

INSERT INTO Usuarios (idUsuario, Tipo_Usuario, Correo_Electronico, Contrasena, Tipo_Documento, Documento, Primer_Nombre, Segundo_Nombre, Primer_Apellido, Segundo_Apellido, Telefono) VALUES
(1, 'Administrador', 'hectorjosemijares@gmail.com', 'ClaveHector2026*', 'C.C', '1000000001', 'Hector', 'Jose', 'Mijares', 'Gonzalez', '3001000001'),
(2, 'Mecanico', 'user2@ridemotors.com', 'ClaveLaura2026*', 'C.C', '1000000002', 'Laura', NULL, 'Martinez', 'Silva', '3001000002'),
(3, 'Mecanico', 'user3@ridemotors.com', 'ClaveRoberto2026*', 'C.C', '1000000003', 'Roberto', 'Antonio', 'Diaz', 'Pardo', '3001000003'),
(4, 'Cliente', 'user4@ridemotors.com', 'ClaveCli04*', 'C.C', '1000000004', 'Claudia', 'Patricia', 'Soto', NULL, '3001000004'),
(5, 'Cliente', 'user5@ridemotors.com', 'ClaveCli05*', 'C.C', '1000000005', 'Fernando', 'Jose', 'Rey', 'Mendez', '3001000005'),
(6, 'Cliente', 'user6@ridemotors.com', 'ClaveCli06*', 'C.C', '1000000006', 'Patricia', 'Elena', 'Rojas', 'Castro', '3001000006'),
(7, 'Cliente', 'user7@ridemotors.com', 'ClaveCli07*', 'C.C', '1000000007', 'Gustavo', NULL, 'Alvarez', 'Mora', '3001000007'),
(8, 'Cliente', 'user8@ridemotors.com', 'ClaveCli08*', 'C.C', '1000000008', 'Sandra', 'Milena', 'Vega', 'Ortiz', '3001000008'),
(9, 'Cliente', 'user9@ridemotors.com', 'ClaveCli09*', 'C.C', '1000000009', 'Hernan', 'Dario', 'Pineda', 'Gil', '3001000009'),
(10, 'Cliente', 'user10@ridemotors.com', 'ClaveCli10*', 'C.C', '1000000010', 'Monica', 'Lucia', 'Acosta', NULL, '3001000010'),
(11, 'Cliente', 'user11@ridemotors.com', 'ClaveCli11*', 'C.C', '1000000011', 'Juan', 'Pablo', 'Perez', 'Diaz', '3001000011'),
(12, 'Cliente', 'user12@ridemotors.com', 'ClaveCli12*', 'C.C', '1000000012', 'Andres', 'Felipe', 'Torres', NULL, '3001000012'),
(13, 'Cliente', 'user13@ridemotors.com', 'ClaveCli13*', 'C.C', '1000000013', 'Maria', NULL, 'Ramirez', 'Castro', '3001000013'),
(14, 'Cliente', 'user14@ridemotors.com', 'ClaveCli14*', 'C.C', '1000000014', 'Miguel', 'Angel', 'Suarez', 'Leon', '3001000014'),
(15, 'Cliente', 'user15@ridemotors.com', 'ClaveCli15*', 'C.C', '1000000015', 'Oscar', 'Ivan', 'Herrera', 'Giraldo', '3001000015'),
(16, 'Cliente', 'user16@ridemotors.com', 'ClaveCli16*', 'C.C', '1000000016', 'Hector', 'Fabio', 'Salazar', 'Ospina', '3001000016'),
(17, 'Cliente', 'user17@ridemotors.com', 'ClaveCli17*', 'C.C', '1000000017', 'Javier', NULL, 'Cardenas', 'Rios', '3001000017'),
(18, 'Cliente', 'user18@ridemotors.com', 'ClaveCli18*', 'C.C', '1000000018', 'Ricardo', 'Enrique', 'Molina', 'Vargas', '3102000018'),
(19, 'Cliente', 'user19@ridemotors.com', 'ClaveCli19*', 'C.C', '1000000019', 'Sergio', 'Alejandro', 'Guzman', NULL, '3102000019'),
(20, 'Cliente', 'user20@ridemotors.com', 'ClaveCli20*', 'C.C', '1000000020', 'Edgar', 'Mauricio', 'Pineda', 'Acosta', '3102000020'),
(21, 'Cliente', 'user21@ridemotors.com', 'ClaveCli21*', 'C.C', '1000000021', 'Fabian', NULL, 'Ortiz', 'Nieto', '3102000021'),
(22, 'Cliente', 'user22@ridemotors.com', 'ClaveCli22*', 'C.C', '1000000022', 'Mauricio', 'Andres', 'Blanco', 'Pena', '3102000022'),
(23, 'Cliente', 'user23@ridemotors.com', 'ClaveCli23*', 'C.C', '1000000023', 'Nelson', 'Dario', 'Quintero', 'Soler', '3102000023'),
(24, 'Cliente', 'user24@ridemotors.com', 'ClaveCli24*', 'C.C', '1000000024', 'Wilson', NULL, 'Duarte', 'Cano', '3102000024'),
(25, 'Cliente', 'user25@ridemotors.com', 'ClaveCli25*', 'C.C', '1000000025', 'Jairo', 'Alonso', 'Forero', 'Baez', '3102000025'),
(26, 'Cliente', 'user26@ridemotors.com', 'ClaveCli26*', 'C.C', '1000000026', 'Cesar', 'Augusto', 'Rincon', 'Mora', '3102000026'),
(27, 'Cliente', 'user27@ridemotors.com', 'ClaveCli27*', 'C.C', '1000000027', 'Alexander', NULL, 'Buitrago', 'Reyes', '3102000027'),
(28, 'Cliente', 'user28@ridemotors.com', 'ClaveCli28*', 'C.C', '1000000028', 'Julian', 'Esteban', 'Arias', 'Luna', '3102000028'),
(29, 'Cliente', 'user29@ridemotors.com', 'ClaveCli29*', 'C.C', '1000000029', 'Ruben', 'Dario', 'Castano', 'Marin', '3102000029'),
(30, 'Cliente', 'user30@ridemotors.com', 'ClaveCli30*', 'C.C', '1000000030', 'Alvaro', 'Jose', 'Velasquez', 'Lara', '3102000030'),
(31, 'Cliente', 'user31@ridemotors.com', 'ClaveCli31*', 'C.C', '1000000031', 'Gabriel', NULL, 'Sarmiento', 'Rico', '3102000031'),
(32, 'Cliente', 'user32@ridemotors.com', 'ClaveCli32*', 'C.C', '1000000032', 'Leonardo', 'Fabio', 'Benavides', 'Soto', '3102000032'),
(33, 'Cliente', 'user33@ridemotors.com', 'ClaveCli33*', 'C.C', '1000000033', 'Ramiro', 'Andres', 'Orozco', NULL, '3102000033'),
(34, 'Cliente', 'user34@ridemotors.com', 'ClaveCli34*', 'C.C', '1000000034', 'Edison', 'Javier', 'Moncada', 'Gallo', '3102000034'),
(35, 'Cliente', 'user35@ridemotors.com', 'ClaveCli35*', 'C.C', '1000000035', 'Maria', 'Fernanda', 'Lopez', 'Ortiz', '3203000035'),
(36, 'Cliente', 'user36@ridemotors.com', 'ClaveCli36*', 'C.C', '1000000036', 'Pedro', 'Jose', 'Sanchez', 'Mora', '3203000036'),
(37, 'Cliente', 'user37@ridemotors.com', 'ClaveCli37*', 'C.C', '1000000037', 'Ana', 'Sofia', 'Vargas', NULL, '3203000037'),
(38, 'Cliente', 'user38@ridemotors.com', 'ClaveCli38*', 'C.C', '1000000038', 'Luis', 'Eduardo', 'Rojas', 'Pena', '3203000038'),
(39, 'Cliente', 'user39@ridemotors.com', 'ClaveCli39*', 'C.C', '1000000039', 'Camila', NULL, 'Moreno', 'Vega', '3203000039'),
(40, 'Cliente', 'user40@ridemotors.com', 'ClaveCli40*', 'C.C', '1000000040', 'Jorge', 'Enrique', 'Navarro', 'Gil', '3203000040'),
(41, 'Cliente', 'user41@ridemotors.com', 'ClaveCli41*', 'C.E', '1000000041', 'Valeria', 'Andrea', 'Cruz', 'Reyes', '3203000041'),
(42, 'Cliente', 'user42@ridemotors.com', 'ClaveCli42*', 'C.E', '1000000042', 'Daniel', 'Mateo', 'Castro', 'Luna', '3203000042'),
(43, 'Cliente', 'user43@ridemotors.com', 'ClaveCli43*', 'C.E', '1000000043', 'Paula', NULL, 'Jimenez', 'Arias', '3203000043'),
(44, 'Cliente', 'user44@ridemotors.com', 'ClaveCli44*', 'C.E', '1000000044', 'Santiago', 'David', 'Ruiz', 'Marin', '3203000044'),
(45, 'Cliente', 'user45@ridemotors.com', 'ClaveCli45*', 'PPT', '1000000045', 'Natalia', 'Carolina', 'Gomez', 'Lara', '3203000045'),
(46, 'Cliente', 'user46@ridemotors.com', 'ClaveCli46*', 'PPT', '1000000046', 'Sebastian', NULL, 'Diaz', 'Rico', '3203000046'),
(47, 'Cliente', 'user47@ridemotors.com', 'ClaveCli47*', 'PPT', '1000000047', 'Juliana', 'Marcela', 'Ramirez', 'Soto', '3203000047'),
(48, 'Cliente', 'user48@ridemotors.com', 'ClaveCli48*', 'Pasaporte', '1000000048', 'Alejandro', 'Jose', 'Torres', NULL, '3203000048'),
(49, 'Cliente', 'user49@ridemotors.com', 'ClaveCli49*', 'Pasaporte', '1000000049', 'Daniela', 'Lucia', 'Silva', 'Mendez', '3203000049'),
(50, 'Cliente', 'user50@ridemotors.com', 'ClaveCli50*', 'Pasaporte', '1000000050', 'Camilo', 'Andres', 'Restrepo', 'Gallo', '3203000050');

INSERT INTO Administradores (idAdministrador, Usuarios_idUsuario, Cargo) VALUES
(1, 1, 'Gerente General y Jefe de Taller');

INSERT INTO Mecanicos (idMecanico, Usuarios_idUsuario, Especialidad, Fecha_Contratacion) VALUES
(1, 1, 'Motores, Transmision y Diagnostico', '2022-01-15'),
(2, 2, 'Electricidad, Electronica y Motos', '2022-02-10'),
(3, 3, 'Frenos, Suspension y Bicicletas', '2022-03-05');

INSERT INTO Clientes (idCliente, Usuarios_idUsuario, Direccion) VALUES
(1, 4, 'Calle 100 # 19-61'),
(2, 5, 'Diagonal 23 # 45-12'),
(3, 6, 'Transversal 78 # 9-20'),
(4, 7, 'Calle 72 # 10-34'),
(5, 8, 'Carrera 7 # 116-50'),
(6, 9, 'Avenida Boyaca # 64-20'),
(7, 10, 'Calle 13 # 68-90'),
(8, 11, 'Carrera 30 # 45-18'),
(9, 12, 'Calle 85 # 14-22'),
(10, 13, 'Avenida Suba # 105-40'),
(11, 14, 'Calle 127 # 45-10'),
(12, 15, 'Carrera 50 # 26-35'),
(13, 16, 'Calle 53 # 24-11'),
(14, 17, 'Avenida Chile # 9-55'),
(15, 18, 'Carrera 68 # 17-40'),
(16, 19, 'Calle 170 # 54-20'),
(17, 20, 'Diagonal 115 # 70-15'),
(18, 21, 'Calle 63 # 13-48'),
(19, 22, 'Carrera 11 # 93-12'),
(20, 23, 'Avenida Americas # 34-60'),
(21, 24, 'Calle 26 # 92-30'),
(22, 25, 'Carrera 19 # 134-25'),
(23, 26, 'Calle 140 # 12-80'),
(24, 27, 'Transversal 23 # 95-14'),
(25, 28, 'Calle 19 # 4-70'),
(26, 29, 'Carrera 24 # 40-19'),
(27, 30, 'Avenida Esperanza # 68-50'),
(28, 31, 'Calle 80 # 69-12'),
(29, 32, 'Carrera 9 # 147-30'),
(30, 33, 'Avenida Primero de Mayo # 38-20'),
(31, 34, 'Calle 134 # 55-18'),
(32, 35, 'Carrera 70 # 52-40'),
(33, 36, 'Calle 34 # 18-25'),
(34, 37, 'Diagonal 40 # 22-10'),
(35, 38, 'Transversal 60 # 114-50'),
(36, 39, 'Calle 153 # 7-45'),
(37, 40, 'Carrera 13 # 60-32'),
(38, 41, 'Avenida El Dorado # 85-10'),
(39, 42, 'Calle 116 # 15-60'),
(40, 43, 'Carrera 58 # 128-14'),
(41, 44, 'Calle 68 # 28-44'),
(42, 45, 'Avenida Ciudad de Cali # 12-90'),
(43, 46, 'Calle 161 # 19-33'),
(44, 47, 'Carrera 27 # 39-15'),
(45, 48, 'Calle 94 # 11-20'),
(46, 49, 'Diagonal 68 # 45-80'),
(47, 50, 'Carrera 80 # 10-55');

INSERT INTO Vehiculos (idVehiculo, Placa, Marca, Modelo, Estado_Actual, Kilometraje, Anio, Tipo, Color, Clientes_Usuarios_idUsuario) VALUES
(1, 'AAA101', 'Chevrolet', 'Onix', 'Bueno', 45000, 2021, 'Carro', 'Blanco', 4),
(2, 'BBB102', 'Renault', 'Duster', 'Regular', 78000, 2019, 'Carro', 'Gris', 5),
(3, 'CCC103', 'Mazda', 'CX-5', 'Bueno', 32000, 2022, 'Carro', 'Rojo', 6),
(4, 'DDD104', 'Toyota', 'Hilux', 'Bueno', 110000, 2018, 'Carro', 'Negro', 7),
(5, 'EEE105', 'Kia', 'Picanto', 'Regular', 25000, 2023, 'Carro', 'Plata', 8),
(6, 'FFF106', 'Yamaha', 'MT-03', 'Bueno', 15000, 2022, 'Moto', 'Azul', 9),
(7, 'GGG107', 'Nissan', 'Versa', 'Bueno', 60000, 2020, 'Carro', 'Gris', 10),
(8, 'HHH108', 'Renault', 'Kangoo', 'Bueno', 85000, 2019, 'Carro', 'Blanco', 11),
(9, 'III109', 'Volkswagen', 'Jetta', 'Critico', 54000, 2020, 'Carro', 'Negro', 12),
(10, 'JJJ110', 'Hyundai', 'Tucson', 'Bueno', 67000, 2019, 'Carro', 'Azul', 13),
(11, 'BIC001', 'Trek', 'Marlin 7', 'Bueno', 1200, 2023, 'Bicicleta', 'Rojo', 14),
(12, 'LLL112', 'Chevrolet', 'Tracker', 'Bueno', 41000, 2021, 'Carro', 'Gris', 15),
(13, 'MMM113', 'Renault', 'Logan', 'Bueno', 92000, 2017, 'Carro', 'Plata', 16),
(14, 'NNN114', 'Toyota', 'Corolla', 'Bueno', 38000, 2021, 'Carro', 'Blanco', 17),
(15, 'OOO115', 'Mazda', 'Mazda 3', 'Regular', 49000, 2020, 'Carro', 'Gris', 18),
(16, 'PPP116', 'Ford', 'Ranger', 'Bueno', 98000, 2019, 'Carro', 'Blanco', 19),
(17, 'QQQ117', 'Kia', 'Sportage', 'Bueno', 58000, 2020, 'Carro', 'Blanco', 20),
(18, 'RRR118', 'Nissan', 'Frontier', 'Bueno', 105000, 2018, 'Carro', 'Blanco', 21),
(19, 'SSS119', 'BMW', '320i', 'Bueno', 35000, 2021, 'Carro', 'Azul', 22),
(20, 'TTT120', 'Audi', 'Q3', 'Regular', 42000, 2020, 'Carro', 'Gris', 23),
(21, 'UUU12A', 'Bajaj', 'Pulsar NS200', 'Bueno', 18000, 2023, 'Moto', 'Negro', 24),
(22, 'VVV12B', 'Honda', 'CB190R', 'Bueno', 22000, 2022, 'Moto', 'Rojo', 25),
(23, 'WWW123', 'Renault', 'Stepway', 'Bueno', 63000, 2019, 'Carro', 'Naranja', 26),
(24, 'XXX124', 'Chevrolet', 'Beat', 'Bueno', 51000, 2020, 'Carro', 'Blanco', 27),
(25, 'YYY125', 'Suzuki', 'Gixxer 250', 'Bueno', 14000, 2022, 'Moto', 'Blanco', 28),
(26, 'ZZZ126', 'Toyota', 'Fortuner', 'Bueno', 74000, 2020, 'Carro', 'Blanco', 29),
(27, 'BIC002', 'Specialized', 'Rockhopper', 'Bueno', 850, 2024, 'Bicicleta', 'Negro', 30),
(28, 'BBC128', 'Volkswagen', 'Gol', 'Bueno', 47000, 2021, 'Carro', 'Rojo', 31),
(29, 'CCD129', 'Nissan', 'Kicks', 'Bueno', 33000, 2022, 'Carro', 'Gris', 32),
(30, 'DDE130', 'Mazda', 'CX-30', 'Bueno', 27000, 2023, 'Carro', 'Azul', 33),
(31, 'EEF131', 'Chevrolet', 'Captiva', 'Regular', 44000, 2021, 'Carro', 'Negro', 34),
(32, 'FFG132', 'Renault', 'Sandero', 'Bueno', 81000, 2018, 'Carro', 'Blanco', 35),
(33, 'GGH133', 'Kia', 'Rio', 'Regular', 53000, 2020, 'Carro', 'Plata', 36),
(34, 'HHI134', 'Suzuki', 'Vitara', 'Bueno', 39000, 2021, 'Carro', 'Rojo', 37),
(35, 'IIJ13C', 'Yamaha', 'FZ25', 'Bueno', 12000, 2023, 'Moto', 'Negro', 38),
(36, 'JJK136', 'Toyota', 'Prado', 'Critico', 95000, 2018, 'Carro', 'Blanco', 39),
(37, 'KKL137', 'Ford', 'Fiesta', 'Regular', 76000, 2017, 'Carro', 'Azul', 40),
(38, 'LLM138', 'Honda', 'Civic', 'Bueno', 48000, 2020, 'Carro', 'Gris', 41),
(39, 'MMN139', 'Nissan', 'March', 'Bueno', 61000, 2019, 'Carro', 'Rojo', 42),
(40, 'NNO140', 'Mitsubishi', 'L200', 'Regular', 90000, 2019, 'Carro', 'Blanco', 43),
(41, 'OOP141', 'Jeep', 'Renegade', 'Bueno', 36000, 2021, 'Carro', 'Verde', 44),
(42, 'PPQ142', 'Peugeot', '2008', 'Bueno', 28000, 2022, 'Carro', 'Blanco', 45),
(43, 'BIC003', 'Giant', 'Talon 2', 'Bueno', 1500, 2022, 'Bicicleta', 'Azul', 46),
(44, 'RRS144', 'Subaru', 'Forester', 'Critico', 64000, 2019, 'Carro', 'Azul', 47),
(45, 'SST14D', 'Kawasaki', 'Z400', 'Bueno', 9000, 2024, 'Moto', 'Verde', 48),
(46, 'TTU146', 'KTM', 'Duke 390', 'Bueno', 11000, 2023, 'Moto', 'Naranja', 49),
(47, 'UUV147', 'Renault', 'Koleos', 'Regular', 55000, 2020, 'Carro', 'Blanco', 50),
(48, 'VVW148', 'Mazda', 'Mazda 2', 'Bueno', 40000, 2021, 'Carro', 'Rojo', 4),
(49, 'WWX149', 'Hyundai', 'Kona', 'Bueno', 24000, 2023, 'Carro', 'Gris', 5),
(50, 'XXY150', 'Volkswagen', 'T-Cross', 'Bueno', 30000, 2022, 'Carro', 'Blanco', 6);

INSERT INTO Tipo_Servicio (idTipo_Servicio, Nombre_Servicio, Descripcion_Servicio) VALUES
(1, 'Cambio de Aceite Sintetico', 'Reemplazo de aceite sintetico 5W30 y filtro de aceite.'),
(2, 'Cambio de Aceite Semisintetico', 'Reemplazo de aceite semisintetico 10W40 y filtro de aceite.'),
(3, 'Alineacion Computarizada', 'Ajuste de angulos de convergencia y camber en 4 ruedas.'),
(4, 'Balanceo de Ruedas', 'Balanceo dinamico con contrapesos de plomo o adhesivos.'),
(5, 'Cambio Pastillas Freno Delantero', 'Instalacion de juego de pastillas delanteras ceramicas.'),
(6, 'Cambio Pastillas Freno Trasero', 'Instalacion de juego de pastillas traseras.'),
(7, 'Rectificacion de Discos', 'Mecanizado de discos de freno para eliminar vibraciones.'),
(8, 'Cambio Liquido de Frenos', 'Purga completa y llenado con liquido DOT 4.'),
(9, 'Diagnostico Escaneo OBD2', 'Lectura y borrado de codigos de falla electronicos.'),
(10, 'Sincronizacion Motor 4 Cil', 'Limpieza de inyectores, cambio de bujias y filtros.'),
(11, 'Sincronizacion Motor 6 Cil', 'Mantenimiento completo de sistema de encendido e inyeccion V6.'),
(12, 'Limpieza Cuerpo Aceleracion', 'Desmontaje y calibracion electronica de mariposa.'),
(13, 'Cambio Kit de Reparticion', 'Reemplazo de correa o cadena de tiempo, tensor y poleas.'),
(14, 'Cambio Kit de Embrague', 'Instalacion de disco, prensa y balinera de clutch.'),
(15, 'Mantenimiento Aire Acondicionado', 'Recarga de gas refrigerante R134a y prueba de fugas.'),
(16, 'Cambio Filtro Aire Motor', 'Reemplazo de elemento filtrante de admision.'),
(17, 'Cambio Filtro Cabina', 'Reemplazo de filtro antipolen del habitaculo.'),
(18, 'Cambio de Bateria', 'Instalacion de bateria nueva y prueba de alternador.'),
(19, 'Revision Sistema Carga', 'Diagnostico de alternador, regulador y arranque.'),
(20, 'Cambio Amortiguadores Delanteros', 'Reemplazo de par de amortiguadores y guardapolvos.'),
(21, 'Cambio Amortiguadores Traseros', 'Reemplazo de par de amortiguadores posteriores.'),
(22, 'Cambio Terminales Direccion', 'Reemplazo de axiales y terminales de caja de direccion.'),
(23, 'Cambio Rotulas Suspension', 'Sustitucion de rotulas inferiores y superiores.'),
(24, 'Cambio Bujes Tijera', 'Prensado e instalacion de bujes de suspension.'),
(25, 'Mantenimiento Caja Automatica', 'Cambio de aceite ATF y filtro de transmision.'),
(26, 'Cambio Valvulina Caja Mecanica', 'Reemplazo de aceite de transmision manual.'),
(27, 'Limpieza Sistema Refrigeracion', 'Lavado de radiador y cambio de refrigerante.'),
(28, 'Cambio Bomba de Agua', 'Reemplazo de bomba de agua y empaque.'),
(29, 'Cambio de Termostato', 'Sustitucion de valvula termostatica del motor.'),
(30, 'Cambio Correa de Accesorios', 'Reemplazo de correa poly-V de alternador y direccion.'),
(31, 'Revision Pre-Tecnomecanica', 'Inspeccion general de gases, luces, frenos y suspension.'),
(32, 'Peritaje Vehicular Completo', 'Revision estructural, mecanica y de pintura para compra.'),
(33, 'Cambio de Bujias Iridium', 'Instalacion de juego de bujias de alto rendimiento.'),
(34, 'Cambio Cables de Alta', 'Sustitucion de cables de encendido.'),
(35, 'Limpieza Inyectores Ultrasonido', 'Prueba en banco y limpieza por ultrasonido.'),
(36, 'Cambio Bomba de Gasolina', 'Reemplazo de pila o modulo completo de combustible.'),
(37, 'Cambio Filtro Combustible', 'Sustitucion de filtro de gasolina o ACPM.'),
(38, 'Reparacion Fuga Aceite Carter', 'Cambio de empaque o sellado de carter de motor.'),
(39, 'Cambio Empaque Tapa Valvulas', 'Eliminacion de fuga de aceite superior.'),
(40, 'Mantenimiento Frenos Tambor', 'Limpieza, graduacion y cambio de bandas traseras.'),
(41, 'Cambio Rodamiento Rueda', 'Sustitucion de balinera o bocin de rueda.'),
(42, 'Alineacion de Luces', 'Calibracion de altura e intensidad de farolas.'),
(43, 'Mantenimiento General Bicicleta', 'Lavado, engrase de cadena, ajuste de cambios y frenos.'),
(44, 'Purga Frenos Hidraulicos Bici', 'Cambio de aceite mineral o DOT en frenos de disco bicicleta.'),
(45, 'Cambio Plumillas Limpiabrisas', 'Instalacion de escobillas delanteras y trasera.'),
(46, 'Cambio Soportes de Motor', 'Reemplazo de soportes hidraulicos o de caucho.'),
(47, 'Revision Sistema Escape', 'Soldadura y cambio de empaques de exhosto.'),
(48, 'Cambio Sensor Oxigeno', 'Sustitucion de sonda lambda pre o post catalizador.'),
(49, 'Mantenimiento Preventivo Moto', 'Tension de cadena, cambio aceite y revision frenos moto.'),
(50, 'Cambio Kit Arrastre Moto', 'Instalacion de piñon, catalina y cadena reforzada.');

INSERT INTO Citas (idCita, Fecha_Hora, Estado_Cita, Motivo, Clientes_Usuarios_idUsuario, Vehiculos_idVehiculo) VALUES
(1, '2026-11-01 08:00:00', 'Completada', 'Mantenimiento 45000 km', 4, 1),
(2, '2026-11-01 09:30:00', 'Completada', 'Ruido al frenar adelante', 5, 2),
(3, '2026-11-02 10:00:00', 'Completada', 'Revision Check Engine', 6, 3),
(4, '2026-11-02 14:00:00', 'Completada', 'Alineacion y balanceo', 7, 4),
(5, '2026-11-03 08:30:00', 'Completada', 'Cambio de aceite', 8, 5),
(6, '2026-11-03 11:00:00', 'Completada', 'Mantenimiento moto 15k', 9, 6),
(7, '2026-11-04 09:00:00', 'Completada', 'Sincronizacion general', 10, 7),
(8, '2026-11-04 15:00:00', 'Completada', 'Falla aire acondicionado', 11, 8),
(9, '2026-11-05 08:00:00', 'Completada', 'Cambio kit reparticion', 12, 9),
(10, '2026-11-05 10:30:00', 'Completada', 'Revision pre tecnomecanica', 13, 10),
(11, '2026-11-06 08:00:00', 'Completada', 'Alistamiento bicicleta MTB', 14, 11),
(12, '2026-11-06 14:00:00', 'Completada', 'Golpe en suspension delantera', 15, 12),
(13, '2026-11-07 09:00:00', 'Completada', 'Cambio embrague duro', 16, 13),
(14, '2026-11-07 11:30:00', 'Completada', 'Cambio aceite sintetico', 17, 14),
(15, '2026-11-08 08:30:00', 'Completada', 'Vibracion en frenado', 18, 15),
(16, '2026-11-08 10:00:00', 'Completada', 'Mantenimiento caja automatica', 19, 16),
(17, '2026-11-09 09:00:00', 'Completada', 'Fuga de refrigerante', 20, 17),
(18, '2026-11-09 14:30:00', 'Completada', 'Cambio amortiguadores', 21, 18),
(19, '2026-11-10 08:00:00', 'Completada', 'Escaneo electronico BMW', 22, 19),
(20, '2026-11-10 11:00:00', 'Completada', 'Cambio pastillas freno', 23, 20),
(21, '2026-11-11 08:30:00', 'Completada', 'Cambio kit arrastre moto', 24, 21),
(22, '2026-11-11 10:00:00', 'Completada', 'Mantenimiento preventivo moto', 25, 22),
(23, '2026-11-12 09:00:00', 'Completada', 'Fuga de aceite por carter', 26, 23),
(24, '2026-11-12 15:00:00', 'Completada', 'Limpieza inyectores', 27, 24),
(25, '2026-11-13 08:00:00', 'Completada', 'Revision moto Gixxer', 28, 25),
(26, '2026-11-13 10:30:00', 'Completada', 'Cambio aceite y filtros', 29, 26),
(27, '2026-11-14 09:00:00', 'Completada', 'Purga frenos bicicleta', 30, 27),
(28, '2026-11-14 14:00:00', 'Completada', 'Alineacion y rotacion', 31, 28),
(29, '2026-11-15 08:30:00', 'Completada', 'Cambio filtro cabina y aire', 32, 29),
(30, '2026-11-15 11:00:00', 'Completada', 'Cambio de bateria', 33, 30),
(31, '2026-11-16 08:00:00', 'Programada', 'Revision sensor oxigeno', 34, 31),
(32, '2026-11-16 10:00:00', 'Programada', 'Cambio correa accesorios', 35, 32),
(33, '2026-11-17 08:30:00', 'Programada', 'Cambio soportes de motor', 36, 33),
(34, '2026-11-17 09:30:00', 'Programada', 'Sincronizacion y bujias', 37, 34),
(35, '2026-11-17 11:00:00', 'Programada', 'Revision general moto', 38, 35),
(36, '2026-11-17 14:00:00', 'Programada', 'Cambio bomba de agua', 39, 36),
(37, '2026-11-17 15:30:00', 'Programada', 'Mantenimiento frenos tambor', 40, 37),
(38, '2026-11-18 08:00:00', 'Programada', 'Peritaje vehicular', 41, 38),
(39, '2026-11-18 09:30:00', 'Programada', 'Cambio aceite semisintetico', 42, 39),
(40, '2026-11-18 11:00:00', 'Programada', 'Revision sistema de carga', 43, 40),
(41, '2026-11-19 00:00:00', 'Sin programar', 'Cambio terminales direccion', 44, 41),
(42, '2026-11-19 00:00:00', 'Sin programar', 'Balanceo de ruedas', 45, 42),
(43, '2026-11-19 00:00:00', 'Sin programar', 'Mantenimiento bicicleta Giant', 46, 43),
(44, '2026-11-20 00:00:00', 'Sin programar', 'Cambio bomba gasolina', 47, 44),
(45, '2026-11-20 00:00:00', 'Sin programar', 'Mantenimiento moto Z400', 48, 45),
(46, '2026-11-21 00:00:00', 'Sin programar', 'Mantenimiento moto KTM', 49, 46),
(47, '2026-11-21 00:00:00', 'Sin programar', 'Cambio empaque tapa valvulas', 50, 47),
(48, '2026-11-22 08:00:00', 'Cancelada', 'Limpieza cuerpo aceleracion', 4, 48),
(49, '2026-11-22 10:30:00', 'Cancelada', 'Alineacion de luces', 5, 49),
(50, '2026-11-23 09:00:00', 'Cancelada', 'Mantenimiento preventivo 30k', 6, 50);

INSERT INTO Servicios (idServicio, Fecha_Ingreso, Estado, Precio, Mecanicos_Usuarios_idUsuario, Citas_idCita, Tipo_Servicio_idTipo_Servicio) VALUES
(1, '2026-11-01', 'Disponible', 210000, 1, 1, 1),
(2, '2026-11-01', 'Disponible', 240000, 3, 2, 5),
(3, '2026-11-02', 'Disponible', 120000, 2, 3, 9),
(4, '2026-11-02', 'Disponible', 95000, 3, 4, 3),
(5, '2026-11-03', 'Disponible', 150000, 1, 5, 2),
(6, '2026-11-03', 'Disponible', 110000, 2, 6, 49),
(7, '2026-11-04', 'Disponible', 350000, 1, 7, 10),
(8, '2026-11-04', 'Disponible', 180000, 2, 8, 15),
(9, '2026-11-05', 'Disponible', 780000, 1, 9, 13),
(10, '2026-11-05', 'Disponible', 130000, 3, 10, 31),
(11, '2026-11-06', 'Disponible', 85000, 3, 11, 43),
(12, '2026-11-06', 'Disponible', 260000, 3, 12, 23),
(13, '2026-11-07', 'Disponible', 890000, 1, 13, 14),
(14, '2026-11-07', 'Disponible', 215000, 1, 14, 1),
(15, '2026-11-08', 'Disponible', 160000, 3, 15, 7),
(16, '2026-11-08', 'Disponible', 540000, 1, 16, 25),
(17, '2026-11-09', 'Disponible', 190000, 1, 17, 27),
(18, '2026-11-09', 'Disponible', 620000, 3, 18, 20),
(19, '2026-11-10', 'Disponible', 150000, 2, 19, 9),
(20, '2026-11-10', 'Disponible', 230000, 3, 20, 6),
(21, '2026-11-11', 'Disponible', 310000, 2, 21, 50),
(22, '2026-11-11', 'Disponible', 115000, 2, 22, 49),
(23, '2026-11-12', 'Disponible', 220000, 1, 23, 38),
(24, '2026-11-12', 'Disponible', 175000, 1, 24, 35),
(25, '2026-11-13', 'Disponible', 120000, 2, 25, 49),
(26, '2026-11-13', 'Disponible', 280000, 1, 26, 1),
(27, '2026-11-14', 'Disponible', 65000, 3, 27, 44),
(28, '2026-11-14', 'Disponible', 95000, 3, 28, 3),
(29, '2026-11-15', 'Disponible', 110000, 1, 29, 17),
(30, '2026-11-15', 'Disponible', 420000, 2, 30, 18),
(31, '2026-11-16', 'En espera', 340000, 2, 31, 48),
(32, '2026-11-16', 'En espera', 145000, 1, 32, 30),
(33, '2026-11-17', 'En espera', 460000, 1, 33, 46),
(34, '2026-11-17', 'En espera', 380000, 1, 34, 10),
(35, '2026-11-17', 'En espera', 110000, 2, 35, 49),
(36, '2026-11-17', 'En espera', 410000, 1, 36, 28),
(37, '2026-11-17', 'En espera', 195000, 3, 37, 40),
(38, '2026-11-18', 'En espera', 250000, 1, 38, 32),
(39, '2026-11-18', 'En espera', 150000, 1, 39, 2),
(40, '2026-11-18', 'En espera', 180000, 2, 40, 19),
(41, '2026-11-19', 'En espera', 275000, 3, 41, 22),
(42, '2026-11-19', 'En espera', 90000, 3, 42, 4),
(43, '2026-11-19', 'En espera', 80000, 3, 43, 43),
(44, '2026-11-20', 'En espera', 490000, 2, 44, 36),
(45, '2026-11-20', 'En espera', 120000, 2, 45, 49),
(46, '2026-11-21', 'En espera', 125000, 2, 46, 49),
(47, '2026-11-21', 'En espera', 165000, 1, 47, 39),
(48, '2026-11-22', 'Inhabilitado', 135000, 1, 48, 12),
(49, '2026-11-22', 'Inhabilitado', 60000, 2, 49, 42),
(50, '2026-11-23', 'Inhabilitado', 210000, 1, 50, 1);

INSERT INTO Notificaciones (idNotificacion, Mensaje, Estado, Fecha_Envio, Clientes_Usuarios_idUsuario, Servicios_idServicio) VALUES
(1, 'Su Chevrolet Onix placa AAA101 esta listo para entrega.', 'Entregado', '2026-11-01', 4, 1),
(2, 'Cambio de pastillas completado en su Renault Duster.', 'Entregado', '2026-11-01', 5, 2),
(3, 'Diagnostico computarizado finalizado para su Mazda CX-5.', 'Entregado', '2026-11-02', 6, 3),
(4, 'Alineacion completada para su Toyota Hilux.', 'Entregado', '2026-11-02', 7, 4),
(5, 'Cambio de aceite realizado en su Kia Picanto.', 'Entregado', '2026-11-03', 8, 5),
(6, 'Su motocicleta Yamaha MT-03 esta lista en taller.', 'Entregado', '2026-11-03', 9, 6),
(7, 'Sincronizacion completada para su Nissan Versa.', 'Entregado', '2026-11-04', 10, 7),
(8, 'Mantenimiento de aire acondicionado terminado en su Kangoo.', 'Entregado', '2026-11-04', 11, 8),
(9, 'Kit de reparticion instalado con exito en su Jetta.', 'Entregado', '2026-11-05', 12, 9),
(10, 'Su Hyundai Tucson aprobo la revision pre-tecnomecanica.', 'Entregado', '2026-11-05', 13, 10),
(11, 'Su bicicleta Trek Marlin 7 esta lista y ajustada.', 'Entregado', '2026-11-06', 14, 11),
(12, 'Suspension revisada y reparada en su Tracker.', 'Entregado', '2026-11-06', 15, 12),
(13, 'Cambio de embrague finalizado en su Renault Logan.', 'Entregado', '2026-11-07', 16, 13),
(14, 'Su Toyota Corolla esta listo para ser retirado.', 'Entregado', '2026-11-07', 17, 14),
(15, 'Rectificacion de discos terminada en su Mazda 3.', 'Entregado', '2026-11-08', 18, 15),
(16, 'Mantenimiento de caja completado en su Ford Ranger.', 'Entregado', '2026-11-08', 19, 16),
(17, 'Sistema de refrigeracion reparado en su Sportage.', 'Entregado', '2026-11-09', 20, 17),
(18, 'Amortiguadores instalados en su Nissan Frontier.', 'Entregado', '2026-11-09', 21, 18),
(19, 'Escaneo electronico finalizado en su BMW 320i.', 'Entregado', '2026-11-10', 22, 19),
(20, 'Pastillas traseras instaladas en su Audi Q3.', 'Entregado', '2026-11-10', 23, 20),
(21, 'Kit de arrastre instalado en su Pulsar NS200.', 'Entregado', '2026-11-11', 24, 21),
(22, 'Mantenimiento preventivo completado en su CB190R.', 'Entregado', '2026-11-11', 25, 22),
(23, 'Fuga de carter reparada en su Renault Stepway.', 'Entregado', '2026-11-12', 26, 23),
(24, 'Limpieza de inyectores terminada en su Chevrolet Beat.', 'Entregado', '2026-11-12', 27, 24),
(25, 'Mantenimiento preventivo completado en su moto Gixxer.', 'Entregado', '2026-11-13', 28, 25),
(26, 'Cambio de aceite finalizado en su Toyota Fortuner.', 'Entregado', '2026-11-13', 29, 26),
(27, 'Purga de frenos hidraulicos lista en su bicicleta Specialized.', 'Entregado', '2026-11-14', 30, 27),
(28, 'Alineacion lista para su Volkswagen Gol.', 'Entregado', '2026-11-14', 31, 28),
(29, 'Filtros cambiados en su Nissan Kicks.', 'Entregado', '2026-11-15', 32, 29),
(30, 'Bateria nueva instalada en su Mazda CX-30.', 'Entregado', '2026-11-15', 33, 30),
(31, 'Cita programada: revision de sensor de oxigeno en espera para su Captiva.', 'Pendiente', '2026-11-16', 34, 31),
(32, 'Cita programada: cambio de correa de accesorios en espera para su Sandero.', 'Pendiente', '2026-11-16', 35, 32),
(33, 'Cita programada: cambio de soportes de motor en espera para su Kia Rio.', 'Pendiente', '2026-11-17', 36, 33),
(34, 'Cita programada: sincronizacion y bujias en espera para su Suzuki Vitara.', 'Pendiente', '2026-11-17', 37, 34),
(35, 'Cita programada: revision general en espera para su Yamaha FZ25.', 'Pendiente', '2026-11-17', 38, 35),
(36, 'Cita programada: cambio de bomba de agua en espera para su Toyota Prado.', 'Pendiente', '2026-11-17', 39, 36),
(37, 'Cita programada: mantenimiento de frenos en espera para su Ford Fiesta.', 'Pendiente', '2026-11-17', 40, 37),
(38, 'Recordatorio de cita programada para peritaje de su Honda Civic.', 'Pendiente', '2026-11-17', 41, 38),
(39, 'Recordatorio de cita programada para cambio de aceite de su Nissan March.', 'Pendiente', '2026-11-17', 42, 39),
(40, 'Recordatorio de cita programada para revision de carga en su Mitsubishi L200.', 'Pendiente', '2026-11-17', 43, 40),
(41, 'Solicitud recibida (sin programar): cambio de terminales para su Jeep Renegade.', 'Pendiente', '2026-11-17', 44, 41),
(42, 'Solicitud recibida (sin programar): balanceo de ruedas para su Peugeot 2008.', 'Pendiente', '2026-11-17', 45, 42),
(43, 'Solicitud recibida (sin programar): mantenimiento para su bicicleta Giant.', 'Pendiente', '2026-11-17', 46, 43),
(44, 'Solicitud recibida (sin programar): cambio bomba gasolina en Subaru Forester.', 'Pendiente', '2026-11-17', 47, 44),
(45, 'Solicitud recibida (sin programar): mantenimiento para su moto Kawasaki Z400.', 'Pendiente', '2026-11-17', 48, 45),
(46, 'Solicitud recibida (sin programar): revision para su moto KTM Duke 390.', 'Pendiente', '2026-11-17', 49, 46),
(47, 'Solicitud recibida (sin programar): cambio empaque en Renault Koleos.', 'Pendiente', '2026-11-17', 50, 47),
(48, 'Su cita y servicio para Mazda 2 fueron cancelados.', 'Cancelado', '2026-11-17', 4, 48),
(49, 'Su cita y servicio para Hyundai Kona fueron cancelados segun su solicitud.', 'Cancelado', '2026-11-17', 5, 49),
(50, 'Su cita y servicio preventivo para VW T-Cross fueron cancelados.', 'Cancelado', '2026-11-17', 6, 50);


-- TRIGGERS VALIDACIONES

-- 1. VALIDACION USUARIOS

DELIMITER $$
CREATE TRIGGER trg_usuarios_bi
BEFORE INSERT ON Usuarios
FOR EACH ROW
BEGIN
    SET NEW.Correo_Electronico = LOWER(NEW.Correo_Electronico);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_usuarios_bu
BEFORE UPDATE ON Usuarios
FOR EACH ROW
BEGIN
    SET NEW.Correo_Electronico = LOWER(NEW.Correo_Electronico);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_usuarios_bd
BEFORE DELETE ON Usuarios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Usuarios (correo_anterior, documento_anterior, nombre_anterior, apellido_anterior, telefono_anterior, tipo_usuario_anterior, accion, cambiado_en, usuario_bd, idUsuario) VALUES 
    (OLD.Correo_Electronico, OLD.Documento, OLD.Primer_Nombre, OLD.Primer_Apellido, OLD.Telefono, OLD.Tipo_Usuario, 'PRE-DELETE', CURDATE(), USER(), OLD.idUsuario);
END $$
DELIMITER ;

-- 2. VALIDACION CLIENTES

DELIMITER $$
CREATE TRIGGER trg_clientes_bi
BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
    SET NEW.Direccion = TRIM(NEW.Direccion);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_clientes_bu
BEFORE UPDATE ON Clientes
FOR EACH ROW
BEGIN
    SET NEW.Direccion = TRIM(NEW.Direccion);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_clientes_bd
BEFORE DELETE ON Clientes
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Clientes (direccion_anterior, accion, cambiado_en, usuario_bd, idCliente) VALUES 
    (OLD.Direccion, 'PRE-DELETE', CURDATE(), USER(), OLD.idCliente);
END $$
DELIMITER ;

-- 3. VALIDACION MECANICOS

DELIMITER $$
CREATE TRIGGER trg_mecanicos_bi
BEFORE INSERT ON Mecanicos
FOR EACH ROW
BEGIN
    SET NEW.Especialidad = TRIM(NEW.Especialidad);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_mecanicos_bu
BEFORE UPDATE ON Mecanicos
FOR EACH ROW
BEGIN
    SET NEW.Especialidad = TRIM(NEW.Especialidad);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_mecanicos_bd
BEFORE DELETE ON Mecanicos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Mecanicos (especialidad_anterior, fecha_contratacion_anterior, accion, cambiado_en, usuario_bd, idMecanico) VALUES 
    (OLD.Especialidad, OLD.Fecha_Contratacion, 'PRE-DELETE', CURDATE(), USER(), OLD.idMecanico);
END $$
DELIMITER ;

-- 4. VALIDACION VEHICULOS

DELIMITER $$
CREATE TRIGGER trg_vehiculos_bi
BEFORE INSERT ON Vehiculos
FOR EACH ROW
BEGIN
    SET NEW.Placa = UPPER(NEW.Placa);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_vehiculos_bu
BEFORE UPDATE ON Vehiculos
FOR EACH ROW
BEGIN
    SET NEW.Placa = UPPER(NEW.Placa);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_vehiculos_bd
BEFORE DELETE ON Vehiculos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Vehiculos (placa_anterior, marca_anterior, modelo_anterior, estado_anterior, kilometraje_anterior, anio_anterior, tipo_anterior, color_anterior, accion, cambiado_en, usuario_bd, idVehiculo) VALUES 
    (OLD.Placa, OLD.Marca, OLD.Modelo, OLD.Estado_Actual, OLD.Kilometraje, OLD.Anio, OLD.Tipo, OLD.Color, 'PRE-DELETE', CURDATE(), USER(), OLD.idVehiculo);
END $$
DELIMITER ;

-- 5. VALIDACION CITAS

DELIMITER $$
CREATE TRIGGER trg_citas_bi
BEFORE INSERT ON Citas
FOR EACH ROW
BEGIN
    SET NEW.Motivo = TRIM(NEW.Motivo);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_citas_bu
BEFORE UPDATE ON Citas
FOR EACH ROW
BEGIN
    SET NEW.Motivo = TRIM(NEW.Motivo);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_citas_bd
BEFORE DELETE ON Citas
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Citas (fecha_hora_anterior, estado_anterior, motivo_anterior, accion, cambiado_en, usuario_bd, idCita) VALUES 
    (DATE(OLD.Fecha_Hora), OLD.Estado_Cita, OLD.Motivo, 'PRE-DELETE', CURDATE(), USER(), OLD.idCita);
END $$
DELIMITER ;

-- 6. VALIDACION SERVICIOS

DELIMITER $$
CREATE TRIGGER trg_servicios_bi
BEFORE INSERT ON Servicios
FOR EACH ROW
BEGIN
    SET NEW.Fecha_Ingreso = CURDATE();
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_servicios_bu
BEFORE UPDATE ON Servicios
FOR EACH ROW
BEGIN
    SET NEW.Precio = ROUND(NEW.Precio, 0);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_servicios_bd
BEFORE DELETE ON Servicios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Servicios (fecha_ingreso_anterior, estado_anterior, precio_anterior, accion, cambiado_en, usuario_bd, idServicio) VALUES 
    (OLD.Fecha_Ingreso, OLD.Estado, OLD.Precio, 'PRE-DELETE', CURDATE(), USER(), OLD.idServicio);
END $$
DELIMITER ;




-- TRIGGERS AUDITORIAS (AFTER)

DELIMITER //

-- 1. AUDITORIA USUARIOS

DELIMITER $$
CREATE TRIGGER trg_usuarios_ai
AFTER INSERT ON Usuarios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Usuarios (correo_nuevo, documento_nuevo, nombre_nuevo, apellido_nuevo, telefono_nuevo, tipo_usuario_nuevo, accion, cambiado_en, usuario_bd, idUsuario) VALUES 
    (NEW.Correo_Electronico, NEW.Documento, NEW.Primer_Nombre, NEW.Primer_Apellido, NEW.Telefono, NEW.Tipo_Usuario, 'INSERT', CURDATE(), USER(), NEW.idUsuario);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_usuarios_au 
AFTER UPDATE ON Usuarios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Usuarios (correo_anterior, correo_nuevo, documento_anterior, documento_nuevo, nombre_anterior, nombre_nuevo, apellido_anterior, apellido_nuevo, telefono_anterior, telefono_nuevo, tipo_usuario_anterior, tipo_usuario_nuevo, accion, cambiado_en, usuario_bd, idUsuario) VALUES 
    (OLD.Correo_Electronico, NEW.Correo_Electronico, OLD.Documento, NEW.Documento, OLD.Primer_Nombre, NEW.Primer_Nombre, OLD.Primer_Apellido, NEW.Primer_Apellido, OLD.Telefono, NEW.Telefono, OLD.Tipo_Usuario, NEW.Tipo_Usuario, 'UPDATE', CURDATE(), USER(), NEW.idUsuario);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_usuarios_ad 
AFTER DELETE ON Usuarios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Usuarios (correo_anterior, documento_anterior, nombre_anterior, apellido_anterior, telefono_anterior, tipo_usuario_anterior, accion, cambiado_en, usuario_bd, idUsuario) VALUES 
    (OLD.Correo_Electronico, OLD.Documento, OLD.Primer_Nombre, OLD.Primer_Apellido, OLD.Telefono, OLD.Tipo_Usuario, 'DELETE', CURDATE(), USER(), OLD.idUsuario);
END $$
DELIMITER ;

-- 2. AUDITORIA CLIENTES

DELIMITER $$
CREATE TRIGGER trg_clientes_ai 
AFTER INSERT ON Clientes
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Clientes (direccion_nuevo, accion, cambiado_en, usuario_bd, idCliente) VALUES 
    (NEW.Direccion, 'INSERT', CURDATE(), USER(), NEW.idCliente);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_clientes_au 
AFTER UPDATE ON Clientes
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Clientes (direccion_anterior, direccion_nuevo, accion, cambiado_en, usuario_bd, idCliente) VALUES 
    (OLD.Direccion, NEW.Direccion, 'UPDATE', CURDATE(), USER(), NEW.idCliente);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_clientes_ad 
AFTER DELETE ON Clientes
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Clientes (direccion_anterior, accion, cambiado_en, usuario_bd, idCliente) VALUES 
    (OLD.Direccion, 'DELETE', CURDATE(), USER(), OLD.idCliente);
END $$
DELIMITER ;

-- 3. AUDITORIA MECANICOS

DELIMITER $$
CREATE TRIGGER trg_mecanicos_ai 
AFTER INSERT ON Mecanicos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Mecanicos (especialidad_nuevo, fecha_contratacion_nuevo, accion, cambiado_en, usuario_bd, idMecanico) VALUES 
    (NEW.Especialidad, NEW.Fecha_Contratacion, 'INSERT', CURDATE(), USER(), NEW.idMecanico);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_mecanicos_au 
AFTER UPDATE ON Mecanicos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Mecanicos (especialidad_anterior, especialidad_nuevo, fecha_contratacion_anterior, fecha_contratacion_nuevo, accion, cambiado_en, usuario_bd, idMecanico) VALUES 
    (OLD.Especialidad, NEW.Especialidad, OLD.Fecha_Contratacion, NEW.Fecha_Contratacion, 'UPDATE', CURDATE(), USER(), NEW.idMecanico);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_mecanicos_ad 
AFTER DELETE ON Mecanicos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Mecanicos (especialidad_anterior, fecha_contratacion_anterior, accion, cambiado_en, usuario_bd, idMecanico) VALUES 
    (OLD.Especialidad, OLD.Fecha_Contratacion, 'DELETE', CURDATE(), USER(), OLD.idMecanico);
END $$
DELIMITER ;

-- 4. AUDITORIA VEHICULOS

DELIMITER $$
CREATE TRIGGER trg_vehiculos_ai 
AFTER INSERT ON Vehiculos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Vehiculos (placa_nueva, marca_nueva, modelo_nuevo, estado_nuevo, kilometraje_nuevo, anio_nuevo, tipo_nuevo, color_nuevo, accion, cambiado_en, usuario_bd, idVehiculo) VALUES 
    (NEW.Placa, NEW.Marca, NEW.Modelo, NEW.Estado_Actual, NEW.Kilometraje, NEW.Anio, NEW.Tipo, NEW.Color, 'INSERT', CURDATE(), USER(), NEW.idVehiculo);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_vehiculos_au 
AFTER UPDATE ON Vehiculos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Vehiculos (placa_anterior, placa_nueva, marca_anterior, marca_nueva, modelo_anterior, modelo_nuevo, estado_anterior, estado_nuevo, kilometraje_anterior, kilometraje_nuevo, anio_anterior, anio_nuevo, tipo_anterior, tipo_nuevo, color_anterior, color_nuevo, accion, cambiado_en, usuario_bd, idVehiculo) VALUES 
    (OLD.Placa, NEW.Placa, OLD.Marca, NEW.Marca, OLD.Modelo, NEW.Modelo, OLD.Estado_Actual, NEW.Estado_Actual, OLD.Kilometraje, NEW.Kilometraje, OLD.Anio, NEW.Anio, OLD.Tipo, NEW.Tipo, OLD.Color, NEW.Color, 'UPDATE', CURDATE(), USER(), NEW.idVehiculo);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_vehiculos_ad 
AFTER DELETE ON Vehiculos
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Vehiculos (placa_anterior, marca_anterior, modelo_anterior, estado_anterior, kilometraje_anterior, anio_anterior, tipo_anterior, color_anterior, accion, cambiado_en, usuario_bd, idVehiculo) VALUES 
    (OLD.Placa, OLD.Marca, OLD.Modelo, OLD.Estado_Actual, OLD.Kilometraje, OLD.Anio, OLD.Tipo, OLD.Color, 'DELETE', CURDATE(), USER(), OLD.idVehiculo);
END $$
DELIMITER ;

-- 5. AUDITORIA CITAS

DELIMITER $$
CREATE TRIGGER trg_citas_ai 
AFTER INSERT ON Citas
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Citas (fecha_hora_nueva, estado_nuevo, motivo_nuevo, accion, cambiado_en, usuario_bd, idCita) VALUES 
    (DATE(NEW.Fecha_Hora), NEW.Estado_Cita, NEW.Motivo, 'INSERT', CURDATE(), USER(), NEW.idCita);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_citas_au 
AFTER UPDATE ON Citas
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Citas (fecha_hora_anterior, fecha_hora_nueva, estado_anterior, estado_nuevo, motivo_anterior, motivo_nuevo, accion, cambiado_en, usuario_bd, idCita) VALUES 
    (DATE(OLD.Fecha_Hora), DATE(NEW.Fecha_Hora), OLD.Estado_Cita, NEW.Estado_Cita, OLD.Motivo, NEW.Motivo, 'UPDATE', CURDATE(), USER(), NEW.idCita);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_citas_ad 
AFTER DELETE ON Citas
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Citas (fecha_hora_anterior, estado_anterior, motivo_anterior, accion, cambiado_en, usuario_bd, idCita) VALUES 
    (DATE(OLD.Fecha_Hora), OLD.Estado_Cita, OLD.Motivo, 'DELETE', CURDATE(), USER(), OLD.idCita);
END $$
DELIMITER ;

-- 6. AUDITORIA SERVICIOS

DELIMITER $$
CREATE TRIGGER trg_servicios_ai 
AFTER INSERT ON Servicios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Servicios (fecha_ingreso_nueva, estado_nuevo, precio_nuevo, accion, cambiado_en, usuario_bd, idServicio) VALUES 
    (NEW.Fecha_Ingreso, NEW.Estado, NEW.Precio, 'INSERT', CURDATE(), USER(), NEW.idServicio);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_servicios_au 
AFTER UPDATE ON Servicios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Servicios (fecha_ingreso_anterior, fecha_ingreso_nueva, estado_anterior, estado_nuevo, precio_anterior, precio_nuevo, accion, cambiado_en, usuario_bd, idServicio) VALUES 
    (OLD.Fecha_Ingreso, NEW.Fecha_Ingreso, OLD.Estado, NEW.Estado, OLD.Precio, NEW.Precio, 'UPDATE', CURDATE(), USER(), NEW.idServicio);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_servicios_ad 
AFTER DELETE ON Servicios
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Servicios (fecha_ingreso_anterior, estado_anterior, precio_anterior, accion, cambiado_en, usuario_bd, idServicio) VALUES 
    (OLD.Fecha_Ingreso, OLD.Estado, OLD.Precio, 'DELETE', CURDATE(), USER(), OLD.idServicio);
END $$
DELIMITER ;



-- CONSULTAS Y SUBCONSULTAS

-- 1. Se necesita analizar cuáles son los tipos de vehículos que presentan mayor actividad dentro del taller, con el
-- propósito de conocer cuántos servicios se han registrado para motos, carros y bicicletas. También se busca 
-- calcular el valor total de los servicios asociados a cada categoría, su precio promedio y los costos máximo y 
-- mínimo. Adicionalmente, se requiere identificar cuántos clientes diferentes han solicitado estos servicios y 
-- cuáles categorías presentan mayor movimiento. Esta información permite al administrador comparar la demanda de 
-- atención según el tipo de vehículo y tomar decisiones sobre la organización de los servicios del taller.
SELECT V.Tipo AS Tipo_Vehiculo, COUNT(S.idServicio) AS Cantidad_Servicios,
COUNT(DISTINCT U.idUsuario) AS Cantidad_Clientes, COUNT(DISTINCT V.idVehiculo) AS Vehiculos_Atendidos,
CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Vehiculos V
INNER JOIN Usuarios U
ON V.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Citas C
ON V.idVehiculo = C.Vehiculos_idVehiculo
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE C.Fecha_Hora BETWEEN '2026-01-01' AND '2026-12-31'
AND S.Estado IN ('Disponible', 'En espera')
GROUP BY V.Tipo
HAVING COUNT(S.idServicio) >= 1
ORDER BY SUM(S.Precio) DESC;

-- 2.Se necesita consultar los vehículos que han recibido servicios en Ride Motors para conocer quiénes son sus 
-- propietarios, qué tipo de vehículo tienen y cuántos servicios se les han registrado. También se busca analizar el
-- comportamiento de los costos, calculando el valor total acumulado, el precio promedio y los valores máximo y 
-- mínimo. Esta información permite al administrador consultar la actividad de cada vehículo, identificar cuáles han
-- generado mayores costos y realizar un seguimiento de los servicios registrados durante el año.
SELECT V.Placa, CONCAT(V.Marca, ' ', V.Modelo) AS Vehiculo, V.Tipo,
CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, COUNT(S.idServicio) AS Cantidad_Servicios,
CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Vehiculos V
INNER JOIN Usuarios U
ON V.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Citas C
ON V.idVehiculo = C.Vehiculos_idVehiculo
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE C.Fecha_Hora BETWEEN '2026-01-01' AND '2026-12-31'
AND V.Tipo IN ('Moto', 'Carro', 'Bicicleta')
GROUP BY V.idVehiculo, V.Placa, V.Marca, V.Modelo, V.Tipo, U.Primer_Nombre, U.Primer_Apellido
HAVING COUNT(S.idServicio) >= 1
ORDER BY SUM(S.Precio) DESC;

-- 3. Se necesita identificar los vehículos cuyos servicios representan los valores económicos más altos para el 
-- taller, con el propósito de analizar qué tipos de vehículos generan mayor actividad y cuáles requieren un 
-- seguimiento más frecuente. La consulta permite conocer la información del vehículo, el propietario, la cantidad
-- de servicios registrados, el valor acumulado, el precio promedio y los valores máximo y mínimo. Además, limita los 
-- resultados a vehículos de tipo moto o carro cuyos servicios se encuentren dentro de un rango de precios determinado.
SELECT V.Placa, CONCAT(V.Marca, ' ', V.Modelo) AS Vehiculo, V.Tipo,
CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Propietario, COUNT(S.idServicio) AS Cantidad_Servicios,
CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Vehiculos V
INNER JOIN Usuarios U
ON V.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Citas C
ON V.idVehiculo = C.Vehiculos_idVehiculo
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE V.Tipo IN ('Moto', 'Carro')
AND S.Precio BETWEEN 100000 AND 1000000
GROUP BY V.idVehiculo, V.Placa, V.Marca,V.Modelo, V.Tipo, U.Primer_Nombre,U.Primer_Apellido
HAVING COUNT(S.idServicio) >= 1
ORDER BY SUM(S.Precio) DESC;

-- 4. Se necesita identificar cuáles vehículos han registrado mayor actividad dentro del taller, teniendo en cuenta
-- la cantidad de servicios asociados y los costos que representan. La consulta permite conocer los datos del 
-- propietario, la placa, marca, modelo, kilometraje y estado actual del vehículo. Además, calcula el valor total, 
-- promedio, máximo y mínimo de los servicios registrados durante un periodo determinado. Esto facilita el 
-- seguimiento de los vehículos que requieren atención frecuente y permite consultar cuánto representan sus servicios para el taller.
SELECT V.Placa, CONCAT(V.Marca, ' ', V.Modelo) AS Vehiculo, V.Tipo, V.Estado_Actual, V.Kilometraje,
CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Propietario, COUNT(S.idServicio) AS Cantidad_Servicios,
CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Vehiculos V
INNER JOIN Usuarios U
ON V.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Citas C
ON V.idVehiculo = C.Vehiculos_idVehiculo
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE C.Fecha_Hora BETWEEN '2026-01-01' AND '2026-12-31'
AND V.Estado_Actual IN ('Regular', 'Critico')
GROUP BY V.idVehiculo, V.Placa, V.Marca, V.Modelo, V.Tipo, V.Estado_Actual, V.Kilometraje, U.Primer_Nombre, 
U.Primer_Apellido
HAVING COUNT(S.idServicio) >= 1
ORDER BY SUM(S.Precio) DESC;

-- 5. Se necesita conocer el valor económico que representan los servicios registrados en Ride Motors, 
-- diferenciando aquellos que se encuentran disponibles y los que todavía están en espera. La consulta permite 
-- identificar al mecánico responsable, su especialidad, la cantidad de servicios asignados y el valor acumulado de
-- estos. También calcula el precio promedio, el valor más alto y el más bajo, facilitando el análisis de la 
-- distribución de los servicios y de los valores asociados a cada trabajador.
SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Mecanico, M.Especialidad, S.Estado, 
COUNT(S.idServicio) AS Cantidad_Servicios,
CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Mecanicos M
INNER JOIN Usuarios U
ON M.Usuarios_idUsuario = U.idUsuario
INNER JOIN Servicios S
ON M.Usuarios_idUsuario = S.Mecanicos_Usuarios_idUsuario
WHERE S.Estado IN ('Disponible', 'En espera')
GROUP BY U.idUsuario, U.Primer_Nombre, U.Primer_Apellido, M.Especialidad, S.Estado
HAVING COUNT(S.idServicio) >= 2
ORDER BY SUM(S.Precio) DESC;

-- 6. Se necesita identificar cuáles clientes representan un mayor valor económico en los servicios registrados 
-- en Ride Motors. Para ello, se consulta la cantidad de servicios asociados a cada cliente, el valor total acumulado 
-- y el precio promedio. También se incluyen los valores más altos y más bajos de sus servicios, permitiendo 
-- comparar los registros y reconocer a los clientes con mayor actividad económica dentro del taller.
SELECT U.idUsuario, 
CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, COUNT(S.idServicio) AS Cantidad_Servicios, 
CONCAT("$", FORMAT(SUM(S.Precio), 0)) AS Valor_Acumulado, CONCAT("$", FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT("$", FORMAT(MAX(S.Precio), 0)) AS Precio_Mayor, CONCAT("$", FORMAT(MIN(S.Precio), 0)) AS Precio_Menor
FROM Usuarios U
INNER JOIN Citas C
ON U.idUsuario = C.Clientes_Usuarios_idUsuario
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE U.Tipo_Usuario = 'Cliente'
AND S.Precio BETWEEN 100000 AND 1000000
GROUP BY U.idUsuario, U.Primer_Nombre, U.Primer_Apellido
HAVING SUM(S.Precio) > 200000
ORDER BY Valor_Acumulado DESC;

-- 7. Se necesita analizar el comportamiento de las citas de los clientes para conocer cuántas han sido programadas
-- y cuántas han sido canceladas. La consulta reúne ambos estados mediante UNION, identifica al cliente y su 
-- vehículo, y permite comparar las fechas de las citas. Además, se utiliza una condición de búsqueda para consultar
-- únicamente los registros de clientes cuyo nombre o apellido contenga una palabra determinada.
SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, V.Placa, V.Marca, C.Fecha_Hora, C.Estado_Cita,
'Cita programada' AS Clasificacion
FROM Citas C
INNER JOIN Usuarios U
ON C.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Vehiculos V
ON C.Vehiculos_idVehiculo = V.idVehiculo
WHERE C.Estado_Cita = 'Programada'
AND (U.Primer_Nombre LIKE '%Ana%' OR U.Primer_Apellido LIKE '%Ana%')

UNION

SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, V.Placa, V.Marca, C.Fecha_Hora, C.Estado_Cita,
'Cita cancelada' AS Clasificacion
FROM Citas C
INNER JOIN Usuarios U
ON C.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Vehiculos V
ON C.Vehiculos_idVehiculo = V.idVehiculo
WHERE C.Estado_Cita = 'Cancelada'
AND ( U.Primer_Nombre LIKE '%Ana%' OR U.Primer_Apellido LIKE '%Ana%'
)
ORDER BY Fecha_Hora DESC;

-- 8. Se necesita conocer qué vehículos han generado mayor actividad en el taller y cuánto representan sus 
-- servicios. La consulta permite visualizar la información del vehículo, su propietario, la cantidad de servicios 
-- registrados y el valor acumulado. También calcula el precio promedio y los valores máximo y mínimo de los servicios 
-- asociados, considerando únicamente los vehículos que tienen registros dentro del rango de fechas establecido.
SELECT V.Placa, V.Marca, V.Modelo, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Propietario,
COUNT(S.idServicio) AS Cantidad_Servicios, CONCAT('$ ',FORMAT(SUM(S.Precio), 0)) AS Valor_Total,
CONCAT('$ ',FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Servicio_Mas_Costoso, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Servicio_Menos_Costoso
FROM Vehiculos V
INNER JOIN Usuarios U
ON V.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Citas C
ON V.idVehiculo = C.Vehiculos_idVehiculo
INNER JOIN Servicios S
ON C.idCita = S.Citas_idCita
WHERE C.Fecha_Hora BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY V.idVehiculo, V.Placa, V.Marca, V.Modelo,
U.Primer_Nombre, U.Primer_Apellido
HAVING COUNT(S.idServicio) >= 1
ORDER BY Valor_Total DESC;

-- 9. Se necesita comparar los servicios que se encuentran en espera con aquellos que ya están disponibles, 
-- identificando a qué clientes pertenecen y cuánto cuesta cada servicio. Esta información permite revisar tanto las 
-- actividades que todavía requieren seguimiento como aquellas que ya aparecen en estado disponible. Se utiliza UNION 
-- para reunir los dos grupos de resultados en una sola consulta.
SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, T.Nombre_Servicio, S.Precio, S.Estado,
'Servicio en espera' AS Clasificacion
FROM Servicios S
INNER JOIN Citas C
ON S.Citas_idCita = C.idCita
INNER JOIN Usuarios U
ON C.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Tipo_Servicio T
ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
WHERE S.Estado = 'En espera'

UNION

SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, T.Nombre_Servicio, S.Precio, S.Estado,
'Servicio disponible' AS Clasificacion
FROM Servicios S
INNER JOIN Citas C
ON S.Citas_idCita = C.idCita
INNER JOIN Usuarios U
ON C.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Tipo_Servicio T
ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
WHERE S.Estado = 'Disponible'
ORDER BY Cliente ASC;

-- 10. Se necesita conocer cómo se distribuyen los servicios entre los mecánicos del taller, identificando cuántos 
-- servicios tiene asignados cada uno y cuál es el valor total de estos. También se requiere conocer el precio promedio,
-- vicio de mayor valor y el de menor valor. Esta información permite comparar la carga de trabajo y analizar los 
-- precios de los servicios asociados a cada mecánico.
SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Mecanico, M.Especialidad,
COUNT(S.idServicio) AS Cantidad_Servicios, CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Total, 
CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio,
CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Mas_Alto, CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Mas_Bajo
FROM Mecanicos M
INNER JOIN Usuarios U
ON M.Usuarios_idUsuario = U.idUsuario
INNER JOIN Servicios S
ON M.Usuarios_idUsuario = S.Mecanicos_Usuarios_idUsuario
WHERE S.Fecha_Ingreso BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY U.idUsuario, U.Primer_Nombre, U.Primer_Apellido, M.Especialidad
HAVING COUNT(S.idServicio) >= 2
ORDER BY Valor_Total DESC;

-- 11. Se necesita comparar las citas que fueron completadas con aquellas que terminaron siendo canceladas, para 
-- conocer el comportamiento de la programación del taller. La consulta reúne ambos tipos de registros y permite 
-- identificar el estado de cada cita, su fecha y el cliente que la solicitó.
SELECT idCita, Fecha_Hora, Estado_Cita, 'Cita completada' AS Clasificacion
FROM Citas
WHERE Estado_Cita = 'Completada'

UNION

SELECT idCita, Fecha_Hora, Estado_Cita, 'Cita cancelada' AS Clasificacion
FROM Citas
WHERE Estado_Cita = 'Cancelada'
ORDER BY Fecha_Hora DESC;

-- 12. Se necesita conocer cuáles son los tipos de servicios que presentan mayor actividad en el taller y cómo se 
-- comportan sus precios. La consulta permite identificar la cantidad de servicios registrados por categoría, su valor 
-- acumulado, el precio promedio y los valores máximo y mínimo. También se limita el análisis a un rango de precios 
-- para facilitar la comparación entre los servicios que se encuentran dentro de ese intervalo.
SELECT T.Nombre_Servicio, COUNT(S.idServicio) AS Cantidad, CONCAT('$ ', FORMAT(SUM(S.Precio), 0)) AS Valor_Acumulado,
CONCAT('$ ', FORMAT(AVG(S.Precio), 0)) AS Precio_Promedio, CONCAT('$ ', FORMAT(MAX(S.Precio), 0)) AS Precio_Maximo, 
CONCAT('$ ', FORMAT(MIN(S.Precio), 0)) AS Precio_Minimo
FROM Tipo_Servicio T
INNER JOIN Servicios S
ON T.idTipo_Servicio = S.Tipo_Servicio_idTipo_Servicio
WHERE S.Precio BETWEEN 100000 AND 500000
GROUP BY T.idTipo_Servicio, T.Nombre_Servicio
HAVING COUNT(S.idServicio) >= 1
ORDER BY Cantidad DESC, Precio_Promedio DESC;

-- 13. Se necesita conocer qué citas se encuentran programadas para organizar las actividades del taller y tener 
-- claridad sobre los próximos vehículos que serán atendidos. La consulta muestra la fecha y hora de cada cita, 
-- el motivo de la solicitud, el nombre del cliente y la información del vehículo asociado, permitiendo llevar un mejor control de la agenda.
SELECT C.idCita, C.Fecha_Hora, C.Motivo, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, V.Placa, 
V.Marca, V.Modelo
FROM Citas C
INNER JOIN Usuarios U 
ON C.Clientes_Usuarios_idUsuario = U.idUsuario
INNER JOIN Vehiculos V 
ON C.Vehiculos_idVehiculo = V.idVehiculo
WHERE C.Estado_Cita = 'Programada'
ORDER BY C.Fecha_Hora ASC;

-- 14. Se necesita identificar los vehículos que se encuentran en estado crítico para conocer cuáles podrían 
-- requerir atención prioritaria en el taller. La consulta permite visualizar la placa, marca, modelo, tipo de 
-- vehículo, kilometraje y los datos del propietario, facilitando la identificación de los vehículos que necesitan una revisión.
SELECT V.Placa, V.Marca, V.Modelo, V.Tipo, V.Kilometraje, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Propietario
FROM Vehiculos V
INNER JOIN Clientes C 
ON V.Clientes_Usuarios_idUsuario = C.Usuarios_idUsuario
INNER JOIN Usuarios U 
ON C.Usuarios_idUsuario = U.idUsuario
WHERE V.Estado_Actual = 'Critico'
ORDER BY V.Kilometraje DESC;

-- 15. Se necesita conocer qué clientes se encuentran registrados en el sistema, incluyendo sus nombres completos, 
-- número de documento, correo electrónico, teléfono y dirección. Esta información permite identificar a cada 
-- cliente, mantener sus datos organizados y facilitar el contacto cuando se requiera informar sobre una cita o el estado de un servicio.
SELECT U.idUsuario, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Nombre_Cliente,
U.Documento, U.Correo_Electronico, U.Telefono, C.Direccion
FROM Usuarios U
INNER JOIN Clientes C 
ON U.idUsuario = C.Usuarios_idUsuario
WHERE U.Tipo_Usuario = 'Cliente'
ORDER BY U.Primer_Nombre ASC;

-- 16. Se necesita conocer qué servicios tiene asignados cada mecánico para llevar un control de las actividades del
-- taller. La consulta permite identificar el nombre del trabajador, su especialidad, los servicios que tiene a 
-- cargo, el estado de cada uno y su precio. Esto facilita la organización del trabajo y permite revisar qué 
-- actividades se encuentran pendientes o disponibles.
SELECT CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Mecanico, 
M.Especialidad, S.idServicio, T.Nombre_Servicio, S.Estado, CONCAT('$ ', FORMAT(S.Precio, 0)) AS Precio
FROM Mecanicos M
INNER JOIN Usuarios U
ON M.Usuarios_idUsuario = U.idUsuario
INNER JOIN Servicios S
ON M.Usuarios_idUsuario = S.Mecanicos_Usuarios_idUsuario
INNER JOIN Tipo_Servicio T
ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
WHERE S.Estado IN ('En espera', 'Disponible')
ORDER BY Mecanico ASC, S.Fecha_Ingreso ASC;

-- 17. Esta consulta permite identificar los vehículos que necesitan mayor atención en el taller. Muestra la placa, 
-- marca, modelo, estado actual y nombre del cliente propietario, facilitando el seguimiento de los vehículos que requieren revisión.
SELECT V.Placa, V.Marca, V.Modelo, V.Estado_Actual, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, 
U.Telefono
FROM Vehiculos V
INNER JOIN Clientes C
ON V.Clientes_Usuarios_idUsuario = C.Usuarios_idUsuario
INNER JOIN Usuarios U 
ON C.Usuarios_idUsuario = U.idUsuario
WHERE V.Estado_Actual = 'Critico'
ORDER BY V.Marca ASC;

-- 18. Esta consulta permite conocer qué mecánicos tienen asignados servicios cuyo precio supera el promedio general
-- del taller. También muestra su especialidad, el tipo de servicio, el estado y el precio. Esto ayuda a revisar 
-- cómo están distribuidas las actividades y los costos entre los mecánicos.

-- Subconsulta para probar por separado:
SELECT CONCAT("$", FORMAT(AVG(Precio), 0)) AS precio
FROM Servicios;

-- Consulta completa:
SELECT U.idUsuario, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Mecanico, M.Especialidad, S.idServicio,
T.Nombre_Servicio, S.Estado, CONCAT('$ ', FORMAT(S.Precio, 0)) AS Precio
FROM Usuarios U
INNER JOIN Mecanicos M
ON U.idUsuario = M.Usuarios_idUsuario
INNER JOIN Servicios S
ON M.Usuarios_idUsuario = S.Mecanicos_Usuarios_idUsuario
INNER JOIN Tipo_Servicio T
ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
WHERE S.Precio >
(
    SELECT AVG(Precio)
    FROM Servicios
)
ORDER BY S.Precio DESC;


-- 19. Permite identificar los servicios que tienen un precio superior al promedio general de los servicios 
-- registrados. Esto ayuda al taller a reconocer cuáles tienen un costo más elevado y revisar sus precios.

-- Subconsulta para probar por separado:
SELECT concat("$", format(AVG(Precio), 0)) as Precio
FROM Servicios;

-- Consulta completa:
SELECT S.idServicio, T.Nombre_Servicio, S.Estado, CONCAT('$ ', FORMAT(S.Precio, 0)) AS Precio
FROM Servicios S
INNER JOIN Tipo_Servicio T
ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
WHERE S.Precio > 
(
SELECT AVG(Precio)
FROM Servicios
)
ORDER BY S.Precio DESC;

-- 20. Esta consulta permite identificar a los clientes que tienen registrados varios vehículos en Ride Motors, 
-- comparando la cantidad de vehículos de cada uno con el promedio de vehículos por cliente.
-- Esto ayuda al taller a reconocer cuáles clientes tienen más vehículos registrados en el sistema.
SELECT U.idUsuario, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Cliente, 
U.Telefono, COUNT(V.idVehiculo) AS Cantidad_Vehiculos
FROM Usuarios U
INNER JOIN Clientes C
ON U.idUsuario = C.Usuarios_idUsuario
INNER JOIN Vehiculos V
ON C.Usuarios_idUsuario = V.Clientes_Usuarios_idUsuario
GROUP BY U.idUsuario, U.Primer_Nombre, U.Primer_Apellido, U.Telefono
HAVING COUNT(V.idVehiculo) > 
(
    SELECT (AVG(Cantidad))
    FROM
    (
        SELECT COUNT(*) AS Cantidad
        FROM Vehiculos
        GROUP BY Clientes_Usuarios_idUsuario
    ) AS Promedio_Vehiculos
)
ORDER BY Cantidad_Vehiculos DESC;

-- 21. Procedimiento almacenado: Consultar servicios según su estado
-- Este procedimiento permite consultar los servicios registrados en Ride Motors según el estado que se indique. 
-- Así, el administrador puede revisar fácilmente los servicios disponibles, en espera o inhabilitados
DROP PROCEDURE IF EXISTS ConsultarServiciosPorEstado;
DELIMITER //
CREATE PROCEDURE ConsultarServiciosPorEstado(IN p_estado VARCHAR(20))
BEGIN
    SELECT S.idServicio, T.Nombre_Servicio, CONCAT(U.Primer_Nombre, ' ', U.Primer_Apellido) AS Mecanico, S.Estado,
	CONCAT('$ ', FORMAT(S.Precio, 0)) AS Precio
    FROM Servicios S
    INNER JOIN Tipo_Servicio T
	ON S.Tipo_Servicio_idTipo_Servicio = T.idTipo_Servicio
    INNER JOIN Usuarios U
	ON S.Mecanicos_Usuarios_idUsuario = U.idUsuario
    WHERE S.Estado = p_estado
    ORDER BY S.Fecha_Ingreso DESC;
END //
DELIMITER ;

CALL ConsultarServiciosPorEstado('En espera');



-- ENCRIPTACIÓN Y DESENCRIPTACIÓN CONTRASEÑA

-- Encriptar contraseña

UPDATE Usuarios SET Contrasena = HEX(AES_ENCRYPT(Contrasena, 'RideMotors_Clave_2026')) WHERE idUsuario > 0;

SELECT idUsuario, Tipo_Usuario, Contrasena
FROM Usuarios;

-- Desencriptar contraseña

SELECT idUsuario, Tipo_Usuario, Correo_Electronico, CAST(AES_DECRYPT(UNHEX(Contrasena), 'RideMotors_Clave_2026') AS CHAR(255)) AS Contrasena_Descifrada
FROM Usuarios
ORDER BY idUsuario;

SELECT * FROM Usuarios;


-- USUARIOS APLICACIÓN Y CONSULTA

-- Usuario 1: Aplicacion

CREATE USER 'app_RideMotors'@'localhost'
IDENTIFIED BY 'ClaveTemporal_A1!2026';

GRANT SELECT, INSERT, UPDATE, DELETE
ON RideMotors.*
TO 'app_RideMotors'@'localhost';

SHOW GRANTS FOR 'app_RideMotors'@'localhost';

REVOKE DELETE
ON RideMotors.*
FROM 'app_RideMotors'@'localhost';

-- Usuario 2: Consulta

CREATE USER 'consulta_RideMotors'@'localhost'
IDENTIFIED BY 'ClaveTemporal_C1!2026';

GRANT SELECT
ON RideMotors.*
TO 'consulta_RideMotors'@'localhost';

SHOW GRANTS FOR 'consulta_RideMotors'@'localhost';

ALTER USER 'consulta_RideMotors'@'localhost'
IDENTIFIED BY 'NuevaClaveTemporal_C2!2026';
