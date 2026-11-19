-- =============================================================================
-- Sistema de Gestión de Objetos Perdidos — UTP · Bases de Datos TS4B4
-- 03_datos_prueba.sql — Datos de prueba realistas, con objetos, reclamaciones
--                       y reportes en TODOS los estados.
--
-- Requiere 01_schema.sql y 02_triggers.sql. Todos los datos son ficticios.
--
-- Estructura:
--   1. Catálogos y personas: INSERT por bloques con lista de columnas.
--   2. Registro de objetos: objeto + rasgos ocultos + historial (RN-20, RN-21).
--   3. Ciclos de vida: cada operación de varios pasos va en una transacción
--      START TRANSACTION … COMMIT (RN-31), en el mismo orden que exigen los
--      triggers (ver 02_triggers.sql).
--
-- Resumen de estados al terminar:
--   Objetos:        14 DISPONIBLE · 2 EN_VERIFICACION · 9 ENTREGADO · 3 DISPUESTO (de 28)
--   Reclamaciones:  4 PENDIENTE · 2 EN_VERIFICACION · 9 APROBADA · 3 RECHAZADA · 1 CANCELADA
--   Reportes:       3 ABIERTO · 3 CON_COINCIDENCIA · 2 CERRADO
--   Disposiciones:  1 DONACION · 1 DESTRUCCION · 1 ENTREGA_AUTORIDAD
-- =============================================================================

USE objetos_perdidos;

-- -----------------------------------------------------------------------------
-- 1. Catálogos
-- -----------------------------------------------------------------------------
INSERT INTO tipo_objeto (id_tipo, nombre, plazo_disposicion_dias) VALUES
  (1,  'Celular',                90),
  (2,  'Billetera',              60),
  (3,  'Documento de identidad', 30),
  (4,  'Llaves',                 60),
  (5,  'Calculadora',            60),
  (6,  'Cuaderno',               30),
  (7,  'Prenda de vestir',       45),
  (8,  'Paraguas',               30),
  (9,  'Audifonos',              60),
  (10, 'Computador portatil',   120),
  (11, 'Botella o termo',        30),
  (12, 'Carne estudiantil',      30);

INSERT INTO lugar (id_lugar, nombre, edificio) VALUES
  (1,  'Biblioteca - Sala de estudio 2', 'Biblioteca'),
  (2,  'Cafeteria central',              'Edificio 1'),
  (3,  'Salon 205',                      'Edificio 13'),
  (4,  'Coliseo mayor',                  'Coliseo'),
  (5,  'Laboratorio de computo 3',       'Edificio 5'),
  (6,  'Auditorio principal',            'Edificio 1'),
  (7,  'Parqueadero de motos',           'Porteria principal'),
  (8,  'Banos segundo piso',             'Edificio 3'),
  (9,  'Plazoleta del lago',             'Exteriores'),
  (10, 'Salon 101',                      'Edificio 7');

-- -----------------------------------------------------------------------------
-- 2. Personas y subclases (especialización parcial y solapada)
--    - 1 a 5: funcionarios. 5 (Valentina) es monitora Y estudiante: solapamiento.
--    - 6 a 18 y 20: solicitantes.
--    - 19 (Gloria): solo PERSONA; recibe un objeto en nombre de su hijo:
--      especialización parcial.
-- -----------------------------------------------------------------------------
INSERT INTO persona (id_persona, tipo_documento, numero_documento, nombres, apellidos, correo, telefono) VALUES
  (1,  'CC', '42110987',   'Laura',          'Gomez Rios',        'laura.gomez@utp.edu.co',        '3104567890'),
  (2,  'CC', '10034567',   'Carlos Andres',  'Mejia Salazar',     'carlos.mejia@utp.edu.co',       '3112345678'),
  (3,  'CC', '42789012',   'Diana Marcela',  'Ospina Duque',      'diana.ospina@utp.edu.co',       '3201234567'),
  (4,  'CC', '10012345',   'Jorge Ivan',     'Restrepo Gil',      'jorge.restrepo@utp.edu.co',     NULL),
  (5,  'CC', '1088456123', 'Valentina',      'Cardona Lopez',     'valentina.cardona@utp.edu.co',  '3157654321'),
  (6,  'CC', '1088234567', 'Ana Maria',      'Ruiz Bedoya',       'ana.ruiz@utp.edu.co',           '3001112233'),
  (7,  'CC', '1093345678', 'Pedro',          'Diaz Londono',      'pedro.diaz@utp.edu.co',         '3002223344'),
  (8,  'CC', '1088567890', 'Santiago',       'Henao Valencia',    'santiago.henao@utp.edu.co',     '3003334455'),
  (9,  'CC', '1004678901', 'Camila',         'Arango Mesa',       'camila.arango@utp.edu.co',      '3004445566'),
  (10, 'CC', '1088789012', 'Juan Esteban',   'Toro Ramirez',      'juan.toro@utp.edu.co',          '3005556677'),
  (11, 'CC', '1112890123', 'Mariana',        'Zapata Correa',     'mariana.zapata@utp.edu.co',     '3006667788'),
  (12, 'TI', '1088901234', 'Daniel',         'Giraldo Patino',    'daniel.giraldo@utp.edu.co',     '3007778899'),
  (13, 'CC', '1089012345', 'Luisa Fernanda', 'Castano Rojas',     'luisa.castano@utp.edu.co',      '3008889900'),
  (14, 'CC', '10123456',   'Hernan',         'Velez Arias',       'hernan.velez@utp.edu.co',       '3109990011'),
  (15, 'CC', '1088112233', 'Sofia',          'Marin Osorio',      'sofia.marin@utp.edu.co',        '3011234567'),
  (16, 'CC', '1088223344', 'Andres Felipe',  'Osorio Grajales',   'andres.osorio@utp.edu.co',      '3012345678'),
  (17, 'CC', '42334455',   'Natalia',        'Quintero Franco',   'natalia.quintero@utp.edu.co',   '3013456789'),
  (18, 'CE', '845123',     'Mateo',          'Rendon Silva',      'mateo.rendon@gmail.com',        '3014567890'),
  (19, 'CC', '24556677',   'Gloria Patricia','Londono Arias',     'gloria.londono@gmail.com',      '3015678901'),
  (20, 'CC', '1088334455', 'Isabella',       'Montoya Ruiz',      'isabella.montoya@utp.edu.co',   '3016789012');

INSERT INTO funcionario (id_persona, cargo, dependencia, fecha_vinculacion, activo) VALUES
  (1, 'Auxiliar administrativa',       'Vicerrectoria de Bienestar Universitario', '2019-02-01', 1),
  (2, 'Coordinador de objetos perdidos','Vicerrectoria de Bienestar Universitario', '2015-07-15', 1),
  (3, 'Supervisora de vigilancia',     'Division de Servicios - Seguridad',        '2018-03-10', 1),
  (4, 'Auxiliar administrativo',       'Vicerrectoria de Bienestar Universitario', '2005-01-20', 1),
  (5, 'Monitora',                      'Vicerrectoria de Bienestar Universitario', '2026-08-01', 1);

INSERT INTO solicitante (id_persona, codigo_institucional, programa, vinculo) VALUES
  (5,  '2023110045', 'Ingenieria Industrial',                 'ESTUDIANTE'),
  (6,  '2022110112', 'Ingenieria de Sistemas y Computacion',  'ESTUDIANTE'),
  (7,  '2024110230', 'Ingenieria Electrica',                  'ESTUDIANTE'),
  (8,  '2021110078', 'Ingenieria Mecanica',                   'ESTUDIANTE'),
  (9,  '2023110301', 'Medicina',                              'ESTUDIANTE'),
  (10, '2022110415', 'Ingenieria Fisica',                     'ESTUDIANTE'),
  (11, '2024110522', 'Administracion Ambiental',              'ESTUDIANTE'),
  (12, '2025110609', 'Ingenieria de Sistemas y Computacion',  'ESTUDIANTE'),
  (13, '2021110733', 'Licenciatura en Musica',                'ESTUDIANTE'),
  (14, 'D-0451',     'Facultad de Ingenierias',               'DOCENTE'),
  (15, '2023110866', 'Quimica Industrial',                    'ESTUDIANTE'),
  (16, '2022110947', 'Ingenieria Mecanica',                   'ESTUDIANTE'),
  (17, 'A-0233',     'Division de Biblioteca',                'ADMINISTRATIVO'),
  (18, NULL,         NULL,                                    'EXTERNO'),
  (20, '2024111020', 'Diseno Industrial',                     'ESTUDIANTE');

-- -----------------------------------------------------------------------------
-- 3. Registro de objetos (RN-01, RN-20, RN-21)
--    Todo objeto nace DISPONIBLE, con al menos un rasgo oculto y la primera
--    fila de su historial. Las tres inserciones van en una transacción.
-- -----------------------------------------------------------------------------
START TRANSACTION;

INSERT INTO objeto (id_objeto, id_tipo, id_lugar, id_funcionario_registro, descripcion_publica, descripcion_interna, fecha_hallazgo, fecha_registro, foto_url, observaciones) VALUES
  (1,  1,  1, 1, 'Celular de color negro',              'Samsung Galaxy A54 negro, funda azul oscuro, pantalla sin rayones', '2026-08-04 10:15:00', '2026-08-04 11:00:00', 'fotos/obj_001.jpg', 'Entregado por un estudiante en la recepcion de la biblioteca'),
  (2,  2,  2, 2, 'Billetera de cuero cafe',             'Billetera de cuero cafe marca Velez, con tarjeta debito y efectivo',  '2026-08-05 13:40:00', '2026-08-05 14:10:00', 'fotos/obj_002.jpg', NULL),
  (3,  8,  9, 4, 'Paraguas negro grande',               'Paraguas negro de golf, mango curvo con cinta roja',                  '2026-08-06 07:30:00', '2026-08-06 08:00:00', 'fotos/obj_003.jpg', NULL),
  (4,  6,  3, 4, 'Cuaderno argollado',                  'Cuaderno argollado de 100 hojas con apuntes de calculo integral',     '2026-08-10 16:20:00', '2026-08-11 08:30:00', NULL,                'Encontrado por personal de aseo'),
  (5,  3,  2, 4, 'Documento de identidad',              'Cedula de ciudadania amarilla con hologramas',                       '2026-08-12 12:05:00', '2026-08-12 12:30:00', NULL,                'Documento oficial: si no se reclama se envia a la Registraduria'),
  (6,  4,  7, 3, 'Llaves con llavero',                  'Cuatro llaves con llavero UTP y destapador metalico',                '2026-09-01 07:10:00', '2026-09-01 07:45:00', 'fotos/obj_006.jpg', 'Halladas por vigilancia en la ronda de la manana'),
  (7,  5,  3, 1, 'Calculadora cientifica',              'Casio fx-991LA plus, iniciales JET en la tapa, sticker amarillo',    '2026-09-03 11:50:00', '2026-09-03 12:15:00', 'fotos/obj_007.jpg', NULL),
  (8,  9,  5, 1, 'Audifonos de diadema azules',         'JBL Tune 510 azules, almohadilla izquierda faltante',                '2026-09-03 17:30:00', '2026-09-04 08:05:00', 'fotos/obj_008.jpg', NULL),
  (9,  1,  2, 2, 'Celular de color blanco',             'iPhone 13 blanco, funda transparente con brillos',                   '2026-09-10 12:40:00', '2026-09-10 13:00:00', 'fotos/obj_009.jpg', NULL),
  (10, 7,  4, 3, 'Chaqueta impermeable verde',          'Chaqueta Columbia verde talla M, recibo de matricula en el bolsillo', '2026-09-15 19:00:00', '2026-09-16 07:30:00', 'fotos/obj_010.jpg', NULL),
  (11, 11, 1, 1, 'Termo gris',                          'Termo Stanley gris de 1 litro con calcomania de Star Wars',          '2026-09-20 15:15:00', '2026-09-20 15:40:00', 'fotos/obj_011.jpg', NULL),
  (12, 12, 6, 2, 'Carne estudiantil',                   'Carne de Ingenieria de Sistemas y Computacion',                      '2026-10-01 10:30:00', '2026-10-01 11:00:00', NULL,                NULL),
  (13, 10, 5, 1, 'Computador portatil gris',            'Lenovo ThinkPad gris, sticker de Linux, cargador USB-C en el maletin', '2026-10-02 18:10:00', '2026-10-02 18:30:00', 'fotos/obj_013.jpg', 'Guardado en caja fuerte'),
  (14, 1,  4, 3, 'Celular de color azul',               'Xiaomi Redmi Note 12 azul, rayon en la esquina superior',            '2026-10-07 20:45:00', '2026-10-08 07:20:00', 'fotos/obj_014.jpg', NULL),
  (15, 2, 10, 1, 'Billetera negra',                     'Billetera negra marca Velez con licencia de conduccion',             '2026-10-14 09:30:00', '2026-10-14 10:00:00', 'fotos/obj_015.jpg', NULL),
  (16, 12, 2, 5, 'Carne estudiantil',                   'Carne de Licenciatura en Musica',                                    '2026-10-20 13:00:00', '2026-10-20 13:20:00', NULL,                NULL),
  (17, 1,  1, 2, 'Celular de color rojo',               'Motorola Moto G rojo, billete de 2.000 doblado dentro de la funda',  '2026-10-28 11:15:00', '2026-10-28 11:40:00', 'fotos/obj_017.jpg', NULL),
  (18, 4,  7, 3, 'Llaves de carro',                     'Llave de carro Mazda con llavero de Stitch',                         '2026-11-03 06:50:00', '2026-11-03 07:15:00', 'fotos/obj_018.jpg', NULL),
  (19, 12, 3, 1, 'Carne estudiantil',                   'Carne de Ingenieria Mecanica',                                       '2026-11-05 08:10:00', '2026-11-05 09:00:00', NULL,                NULL),
  (20, 9,  8, 1, 'Audifonos inalambricos negros',       'Sony WF-1000XM4, estuche negro con iniciales I.M. grabadas',         '2026-11-05 10:20:00', '2026-11-05 10:45:00', 'fotos/obj_020.jpg', NULL),
  (21, 5, 10, 5, 'Calculadora cientifica',              'Casio fx-570 con el nombre Tomas escrito atras',                     '2026-11-05 14:00:00', '2026-11-05 14:30:00', 'fotos/obj_021.jpg', NULL),
  (22, 1,  9, 3, 'Celular de color rosado',             'Samsung Galaxy A14, funda rosada, fondo de pantalla de un gato',     '2026-11-10 16:30:00', '2026-11-10 17:00:00', 'fotos/obj_022.jpg', NULL),
  (23, 8,  1, 5, 'Paraguas azul',                       'Paraguas azul con mango de madera en forma de baston',               '2026-11-12 09:40:00', '2026-11-12 10:00:00', 'fotos/obj_023.jpg', NULL),
  (24, 6,  3, 1, 'Cuaderno cuadriculado',               'Cuaderno cuadriculado con apuntes de Bases de Datos',                '2026-11-14 12:00:00', '2026-11-14 12:20:00', NULL,                NULL),
  (25, 1,  2, 2, 'Celular de color negro',              'Celular con funda tipo billetera y escudo del Deportivo Pereira',    '2026-11-17 13:10:00', '2026-11-17 13:30:00', 'fotos/obj_025.jpg', NULL),
  (26, 7,  4, 3, 'Gorra blanca',                        'Gorra blanca con el logo de la UTP bordado',                         '2026-11-18 18:00:00', '2026-11-18 18:30:00', 'fotos/obj_026.jpg', NULL),
  (27, 3,  6, 2, 'Documento de identidad',              'Tarjeta de identidad azul de un menor de edad',                      '2026-10-15 10:00:00', '2026-10-15 10:20:00', NULL,                'Hallada tras un evento de colegios en el auditorio'),
  (28, 6,  1, 1, 'Cuaderno de dibujo',                  'Libreta de dibujo con bocetos a lapiz y nombre Sara en la portada',  '2026-09-25 14:30:00', '2026-09-25 15:00:00', NULL,                NULL);

INSERT INTO rasgo_oculto (id_objeto, numero_rasgo, pregunta, respuesta_secreta) VALUES
  (1,  1, 'Que imagen tiene de fondo de pantalla?',          'Un perro labrador'),
  (1,  2, 'Que tiene pegado detras de la funda?',            'Una calcomania de la UTP'),
  (2,  1, 'Que tarjeta tiene adentro?',                      'Tarjeta debito Bancolombia'),
  (2,  2, 'Cuanto efectivo habia aproximadamente?',          'Unos 50.000 pesos'),
  (3,  1, 'Que tiene amarrado en el mango?',                 'Una cinta roja'),
  (4,  1, 'De que materia son los apuntes?',                 'Calculo integral'),
  (4,  2, 'Que nombre esta escrito en la primera hoja?',     'Esteban'),
  (5,  1, 'Cual es el numero del documento?',                '1088345678'),
  (6,  1, 'Cuantas llaves tiene el llavero?',                'Cuatro'),
  (6,  2, 'Que otro objeto cuelga del llavero?',             'Un destapador'),
  (7,  1, 'Que tiene escrito en la tapa?',                   'Las iniciales JET'),
  (7,  2, 'De que color es el sticker de atras?',            'Amarillo'),
  (8,  1, 'Que le falta a uno de los audifonos?',            'La almohadilla izquierda'),
  (9,  1, 'Que imagen tiene en la pantalla de bloqueo?',     'Una playa'),
  (9,  2, 'Como es la funda?',                               'Transparente con brillos'),
  (10, 1, 'Que hay en el bolsillo interior?',                'Un recibo de matricula'),
  (10, 2, 'Que talla es?',                                   'M'),
  (11, 1, 'Que calcomania tiene?',                           'Una de Star Wars'),
  (12, 1, 'Que programa aparece en el carne?',               'Ingenieria de Sistemas y Computacion'),
  (13, 1, 'Que usuario aparece en la pantalla de inicio?',   'hvelez'),
  (13, 2, 'Que calcomania tiene en la tapa?',                'El logo de Linux'),
  (13, 3, 'Que hay en el bolsillo del maletin?',             'Un cargador USB-C'),
  (14, 1, 'Que fondo de pantalla tiene?',                    'Un atardecer'),
  (14, 2, 'Que dano visible tiene la pantalla?',             'Un rayon en la esquina superior'),
  (15, 1, 'Que documento tiene adentro?',                    'Licencia de conduccion'),
  (15, 2, 'De que marca es?',                                'Velez'),
  (16, 1, 'Que programa aparece en el carne?',               'Licenciatura en Musica'),
  (17, 1, 'Que fondo de pantalla tiene?',                    'Una foto familiar'),
  (17, 2, 'Que hay dentro de la funda?',                     'Un billete de 2.000'),
  (18, 1, 'De que marca es el carro?',                       'Mazda'),
  (18, 2, 'Que llavero tiene?',                              'Un muneco de Stitch'),
  (19, 1, 'Que programa aparece en el carne?',               'Ingenieria Mecanica'),
  (20, 1, 'De que color es el estuche?',                     'Negro'),
  (20, 2, 'Que tiene grabado el estuche?',                   'Las iniciales I.M.'),
  (21, 1, 'Que nombre esta escrito atras?',                  'Tomas'),
  (22, 1, 'Que fondo de pantalla tiene?',                    'Un gato'),
  (22, 2, 'De que color es la funda?',                       'Rosada'),
  (23, 1, 'Como es el mango?',                               'De madera en forma de baston'),
  (24, 1, 'De que materia son los apuntes?',                 'Bases de Datos'),
  (25, 1, 'Que imagen tiene la funda?',                      'El escudo del Deportivo Pereira'),
  (25, 2, 'Que hay en el compartimento de la funda?',        'Un carne'),
  (26, 1, 'Que logo tiene bordado?',                         'El de la UTP'),
  (27, 1, 'Que nombre aparece en el documento?',             'Martin'),
  (28, 1, 'Que nombre esta en la portada?',                  'Sara');

INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo) VALUES
  (1,  1, 1, 1, '2026-08-04 11:00:00', 'Registro del objeto'),
  (2,  1, 1, 2, '2026-08-05 14:10:00', 'Registro del objeto'),
  (3,  1, 1, 4, '2026-08-06 08:00:00', 'Registro del objeto'),
  (4,  1, 1, 4, '2026-08-11 08:30:00', 'Registro del objeto'),
  (5,  1, 1, 4, '2026-08-12 12:30:00', 'Registro del objeto'),
  (6,  1, 1, 3, '2026-09-01 07:45:00', 'Registro del objeto'),
  (7,  1, 1, 1, '2026-09-03 12:15:00', 'Registro del objeto'),
  (8,  1, 1, 1, '2026-09-04 08:05:00', 'Registro del objeto'),
  (9,  1, 1, 2, '2026-09-10 13:00:00', 'Registro del objeto'),
  (10, 1, 1, 3, '2026-09-16 07:30:00', 'Registro del objeto'),
  (11, 1, 1, 1, '2026-09-20 15:40:00', 'Registro del objeto'),
  (12, 1, 1, 2, '2026-10-01 11:00:00', 'Registro del objeto'),
  (13, 1, 1, 1, '2026-10-02 18:30:00', 'Registro del objeto'),
  (14, 1, 1, 3, '2026-10-08 07:20:00', 'Registro del objeto'),
  (15, 1, 1, 1, '2026-10-14 10:00:00', 'Registro del objeto'),
  (16, 1, 1, 5, '2026-10-20 13:20:00', 'Registro del objeto'),
  (17, 1, 1, 2, '2026-10-28 11:40:00', 'Registro del objeto'),
  (18, 1, 1, 3, '2026-11-03 07:15:00', 'Registro del objeto'),
  (19, 1, 1, 1, '2026-11-05 09:00:00', 'Registro del objeto'),
  (20, 1, 1, 1, '2026-11-05 10:45:00', 'Registro del objeto'),
  (21, 1, 1, 5, '2026-11-05 14:30:00', 'Registro del objeto'),
  (22, 1, 1, 3, '2026-11-10 17:00:00', 'Registro del objeto'),
  (23, 1, 1, 5, '2026-11-12 10:00:00', 'Registro del objeto'),
  (24, 1, 1, 1, '2026-11-14 12:20:00', 'Registro del objeto'),
  (25, 1, 1, 2, '2026-11-17 13:30:00', 'Registro del objeto'),
  (26, 1, 1, 3, '2026-11-18 18:30:00', 'Registro del objeto'),
  (27, 1, 1, 2, '2026-10-15 10:20:00', 'Registro del objeto'),
  (28, 1, 1, 1, '2026-09-25 15:00:00', 'Registro del objeto');

COMMIT;

-- -----------------------------------------------------------------------------
-- 4. Reclamaciones con sus respuestas a los rasgos ocultos (extensión B).
--    Todas nacen PENDIENTE (RN-15) y con coincide = NULL (sin evaluar).
-- -----------------------------------------------------------------------------
START TRANSACTION;

INSERT INTO reclamacion (id_reclamacion, id_objeto, id_persona, fecha_solicitud, informacion_verificacion) VALUES
  (1,  1,  6,  '2026-08-05 09:00:00', 'Perdi un celular Samsung negro en la biblioteca el lunes en la manana'),
  (2,  1,  7,  '2026-08-06 08:00:00', 'Es mi Samsung A54, lo deje cargando en la sala 2 de la biblioteca. Tengo la factura'),
  (3,  2,  9,  '2026-08-05 16:00:00', 'Billetera cafe Velez con mi tarjeta debito, la deje en la cafeteria al almorzar'),
  (4,  6,  8,  '2026-09-02 10:00:00', 'Son las llaves de mi casa, se me cayeron al parquear la moto'),
  (5,  7,  10, '2026-09-04 08:30:00', 'Calculadora Casio con mis iniciales en la tapa, la olvide en el salon 205'),
  (6,  9,  11, '2026-09-11 09:15:00', 'iPhone 13 blanco con funda de brillos, lo deje en una mesa de la cafeteria'),
  (7,  12, 12, '2026-10-02 07:40:00', 'Es mi carne, lo perdi en la charla del auditorio'),
  (8,  13, 14, '2026-10-02 19:00:00', 'Mi portatil Lenovo de trabajo, lo deje en el laboratorio 3 despues de clase'),
  (9,  14, 18, '2026-10-08 10:00:00', 'Perdi un celular azul en un partido en el coliseo'),
  (10, 14, 17, '2026-11-15 11:00:00', 'Creo que es mi Redmi azul, lo perdi a comienzos de octubre en el coliseo'),
  (11, 15, 13, '2026-10-16 08:00:00', 'Billetera negra Velez con mi licencia de conduccion, la perdi en el salon 101'),
  (12, 17, 15, '2026-10-29 08:00:00', 'Motorola rojo, lo deje en la biblioteca. Tiene un billete doblado en la funda'),
  (13, 18, 10, '2026-11-04 09:30:00', 'Son las llaves de mi carro Mazda, llavero de Stitch'),
  (14, 19, 16, '2026-11-06 07:50:00', 'Mi carne de Ingenieria Mecanica, se me cayo en el salon 205'),
  (15, 20, 20, '2026-11-06 12:00:00', 'Mis audifonos Sony, estuche negro con mis iniciales'),
  (16, 22, 9,  '2026-11-11 08:00:00', 'Creo que es mi celular rosado'),
  (17, 25, 12, '2026-11-18 09:00:00', 'Celular negro con funda del Deportivo Pereira, lo deje en la cafeteria'),
  (18, 23, 5,  '2026-11-13 12:30:00', 'Paraguas azul con mango de madera, lo deje en la biblioteca'),
  (19, 17, 18, '2026-10-29 15:00:00', 'Perdi un celular rojo en la biblioteca');

INSERT INTO respuesta_rasgo (id_reclamacion, numero_rasgo, id_objeto, respuesta_dada, coincide) VALUES
  (1,  1, 1,  'Una foto de la playa',                 NULL),
  (1,  2, 1,  'No tiene nada pegado',                 NULL),
  (2,  1, 1,  'Mi perro, un labrador',                NULL),
  (2,  2, 1,  'Un sticker de la UTP',                 NULL),
  (3,  1, 2,  'Tarjeta debito de Bancolombia',        NULL),
  (3,  2, 2,  'Como 50 mil pesos',                    NULL),
  (4,  1, 6,  'Cuatro llaves',                        NULL),
  (4,  2, 6,  'Un destapador de botellas',            NULL),
  (5,  1, 7,  'Mis iniciales, JET',                   NULL),
  (5,  2, 7,  'Amarillo',                             NULL),
  (6,  1, 9,  'Una playa',                            NULL),
  (6,  2, 9,  'Transparente con brillitos',           NULL),
  (7,  1, 12, 'Ingenieria de Sistemas',               NULL),
  (8,  1, 13, 'hvelez',                               NULL),
  (8,  2, 13, 'El pinguino de Linux',                 NULL),
  (8,  3, 13, 'Un cargador',                          NULL),
  (9,  1, 14, 'Un paisaje de montanas',               NULL),
  (9,  2, 14, 'No recuerdo',                          NULL),
  (10, 1, 14, 'Un atardecer en la playa',             NULL),
  (10, 2, 14, 'Tiene un rayon arriba',                NULL),
  (11, 1, 15, 'Mi licencia de conduccion',            NULL),
  (11, 2, 15, 'Velez',                                NULL),
  (12, 1, 17, 'Una foto con mi familia',              NULL),
  (12, 2, 17, 'Un billete de dos mil',                NULL),
  (13, 1, 18, 'Mazda',                                NULL),
  (13, 2, 18, 'Stitch',                               NULL),
  (14, 1, 19, 'Ingenieria Mecanica',                  NULL),
  (15, 1, 20, 'Negro',                                NULL),
  (15, 2, 20, 'I.M.',                                 NULL),
  (16, 1, 22, 'Un gato',                              NULL),
  (16, 2, 22, 'Rosada',                               NULL),
  (17, 1, 25, 'El escudo del Pereira',                NULL),
  (17, 2, 25, 'Si, ahi guardo el carne',              NULL),
  (18, 1, 23, 'El mango es de madera',                NULL),
  (19, 1, 17, 'Un paisaje',                           NULL),
  (19, 2, 17, 'No se',                                NULL);

COMMIT;

-- -----------------------------------------------------------------------------
-- 5. Ciclos de vida (RN-31). Patrones de transacción:
--
--   INICIAR VERIFICACIÓN: reclamación PENDIENTE->EN_VERIFICACION, objeto
--                         DISPONIBLE->EN_VERIFICACION, fila de historial.
--   RECHAZAR:             evaluar respuestas, reclamación ->RECHAZADA, objeto
--                         ->DISPONIBLE, fila de historial.
--   APROBAR Y ENTREGAR:   evaluar respuestas, reclamación ->APROBADA, INSERT
--                         entrega, objeto ->ENTREGADO, historial, rechazar las
--                         demás reclamaciones pendientes del objeto.
-- -----------------------------------------------------------------------------

-- Objeto 1: primero se rechaza a Ana (respuestas incorrectas) ----------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 2 WHERE id_reclamacion = 1;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 1;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (1, 2, 2, 2, '2026-08-05 10:00:00', 'Inicia verificacion de la reclamacion 1');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 0 WHERE id_reclamacion = 1;
UPDATE reclamacion
   SET id_estado = 4, fecha_resolucion = '2026-08-05 10:30:00',
       observaciones = 'Ninguna respuesta coincide con los rasgos ocultos'
 WHERE id_reclamacion = 1;
UPDATE objeto SET id_estado = 1 WHERE id_objeto = 1;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (1, 3, 1, 2, '2026-08-05 10:30:00', 'Reclamacion 1 rechazada; vuelve a disponible');
COMMIT;

-- Objeto 1: se aprueba a Pedro; recibe su madre (persona sin subclase) --------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 2 WHERE id_reclamacion = 2;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 1;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (1, 4, 2, 2, '2026-08-06 09:00:00', 'Inicia verificacion de la reclamacion 2');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 2;
UPDATE reclamacion
   SET id_estado = 3, fecha_resolucion = '2026-08-06 09:20:00',
       observaciones = 'Respuestas correctas y presenta factura de compra'
 WHERE id_reclamacion = 2;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (1, 1, 2, 2, 19, '2026-08-07 16:00:00', 'Recibe la madre del estudiante con autorizacion escrita y copia del documento');
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 1;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (1, 5, 3, 2, '2026-08-07 16:00:00', 'Entregado por la reclamacion 2');
COMMIT;

-- Objeto 2: Camila ------------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 1 WHERE id_reclamacion = 3;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 2;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (2, 2, 2, 1, '2026-08-06 08:30:00', 'Inicia verificacion de la reclamacion 3');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 3;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-08-06 08:45:00',
       observaciones = 'Coinciden la tarjeta y el monto' WHERE id_reclamacion = 3;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (2, 2, 3, 1, 9, '2026-08-06 08:50:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 2;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (2, 3, 3, 1, '2026-08-06 08:50:00', 'Entregado por la reclamacion 3');
COMMIT;

-- Objeto 6: Santiago ----------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 3 WHERE id_reclamacion = 4;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 6;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (6, 2, 2, 3, '2026-09-02 10:15:00', 'Inicia verificacion de la reclamacion 4');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 4;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-09-02 10:30:00' WHERE id_reclamacion = 4;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (3, 6, 4, 3, 8, '2026-09-02 10:35:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 6;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (6, 3, 3, 3, '2026-09-02 10:35:00', 'Entregado por la reclamacion 4');
COMMIT;

-- Objeto 7: Juan Esteban ------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 1 WHERE id_reclamacion = 5;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 7;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (7, 2, 2, 1, '2026-09-04 09:00:00', 'Inicia verificacion de la reclamacion 5');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 5;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-09-04 09:10:00' WHERE id_reclamacion = 5;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (4, 7, 5, 1, 10, '2026-09-04 09:15:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 7;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (7, 3, 3, 1, '2026-09-04 09:15:00', 'Entregado por la reclamacion 5');
COMMIT;

-- Objeto 9: Mariana -----------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 2 WHERE id_reclamacion = 6;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 9;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (9, 2, 2, 2, '2026-09-11 10:00:00', 'Inicia verificacion de la reclamacion 6');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 6;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-09-11 10:20:00',
       observaciones = 'Desbloquea el equipo frente al funcionario' WHERE id_reclamacion = 6;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (5, 9, 6, 2, 11, '2026-09-12 08:00:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 9;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (9, 3, 3, 2, '2026-09-12 08:00:00', 'Entregado por la reclamacion 6');
COMMIT;

-- Objeto 12: Daniel -----------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 2 WHERE id_reclamacion = 7;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 12;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (12, 2, 2, 2, '2026-10-02 08:00:00', 'Inicia verificacion de la reclamacion 7');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 7;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-10-02 08:05:00',
       observaciones = 'La foto del carne corresponde al reclamante' WHERE id_reclamacion = 7;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (6, 12, 7, 2, 12, '2026-10-02 08:10:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 12;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (12, 3, 3, 2, '2026-10-02 08:10:00', 'Entregado por la reclamacion 7');
COMMIT;

-- Objeto 13: profesor Hernan (docente) -----------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 1 WHERE id_reclamacion = 8;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 13;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (13, 2, 2, 1, '2026-10-03 07:30:00', 'Inicia verificacion de la reclamacion 8');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 8;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-10-03 07:50:00',
       observaciones = 'Inicia sesion en el equipo frente al funcionario' WHERE id_reclamacion = 8;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (7, 13, 8, 1, 14, '2026-10-03 08:00:00', 'Se retira de la caja fuerte');
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 13;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (13, 3, 3, 1, '2026-10-03 08:00:00', 'Entregado por la reclamacion 8');
COMMIT;

-- Objeto 14: Mateo (externo) rechazado; Natalia queda PENDIENTE ----------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 3 WHERE id_reclamacion = 9;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 14;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (14, 2, 2, 3, '2026-10-09 08:00:00', 'Inicia verificacion de la reclamacion 9');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 0 WHERE id_reclamacion = 9;
UPDATE reclamacion SET id_estado = 4, fecha_resolucion = '2026-10-09 08:20:00',
       observaciones = 'No conoce el fondo de pantalla ni el dano de la pantalla' WHERE id_reclamacion = 9;
UPDATE objeto SET id_estado = 1 WHERE id_objeto = 14;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (14, 3, 1, 3, '2026-10-09 08:20:00', 'Reclamacion 9 rechazada; vuelve a disponible');
COMMIT;

-- Objeto 17: Sofia aprobada; la reclamacion pendiente de Mateo se rechaza ------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 2 WHERE id_reclamacion = 12;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 17;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (17, 2, 2, 2, '2026-10-30 08:00:00', 'Inicia verificacion de la reclamacion 12');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 12;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-10-30 08:15:00' WHERE id_reclamacion = 12;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (8, 17, 12, 2, 15, '2026-10-30 08:20:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 17;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (17, 3, 3, 2, '2026-10-30 08:20:00', 'Entregado por la reclamacion 12');
UPDATE reclamacion SET id_estado = 4, id_funcionario_verifica = 2, fecha_resolucion = '2026-10-30 08:20:00',
       observaciones = 'Objeto entregado a otra reclamante con propiedad verificada' WHERE id_reclamacion = 19;
COMMIT;

-- Objeto 19: Andres -----------------------------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 1 WHERE id_reclamacion = 14;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 19;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (19, 2, 2, 1, '2026-11-06 08:00:00', 'Inicia verificacion de la reclamacion 14');
COMMIT;

START TRANSACTION;
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 14;
UPDATE reclamacion SET id_estado = 3, fecha_resolucion = '2026-11-06 08:05:00' WHERE id_reclamacion = 14;
INSERT INTO entrega (id_entrega, id_objeto, id_reclamacion, id_funcionario_entrega, id_persona_recibe, fecha_entrega, observaciones)
VALUES (9, 19, 14, 1, 16, '2026-11-06 08:10:00', NULL);
UPDATE objeto SET id_estado = 3 WHERE id_objeto = 19;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (19, 3, 3, 1, '2026-11-06 08:10:00', 'Entregado por la reclamacion 14');
COMMIT;

-- Objeto 15: Luisa queda EN_VERIFICACION (una respuesta aun sin evaluar) --------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 1 WHERE id_reclamacion = 11;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 15;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (15, 2, 2, 1, '2026-10-16 09:00:00', 'Inicia verificacion de la reclamacion 11');
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 11 AND numero_rasgo = 1;
COMMIT;

-- Objeto 20: Isabella queda EN_VERIFICACION -------------------------------------
START TRANSACTION;
UPDATE reclamacion SET id_estado = 2, id_funcionario_verifica = 5 WHERE id_reclamacion = 15;
UPDATE objeto SET id_estado = 2 WHERE id_objeto = 20;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (20, 2, 2, 5, '2026-11-06 13:00:00', 'Inicia verificacion de la reclamacion 15');
UPDATE respuesta_rasgo SET coincide = 1 WHERE id_reclamacion = 15 AND numero_rasgo = 1;
COMMIT;

-- Objeto 22: Camila desiste (PENDIENTE -> CANCELADA) ---------------------------
UPDATE reclamacion SET id_estado = 5, fecha_resolucion = '2026-11-12 07:30:00',
       observaciones = 'La reclamante encontro su celular en casa'
 WHERE id_reclamacion = 16;

-- -----------------------------------------------------------------------------
-- 6. Disposición final (extensión C): objeto + subclase + estado + historial
--    en una transacción (RN-25, RN-27 totalidad, RN-31).
-- -----------------------------------------------------------------------------

-- Objeto 3 (paraguas, plazo 30 dias, hallado 2026-08-06): DONACION
START TRANSACTION;
INSERT INTO disposicion_final (id_disposicion, id_objeto, id_funcionario_autoriza, tipo_disposicion, fecha_disposicion, observaciones)
VALUES (1, 3, 2, 'DONACION', '2026-09-20 10:00:00', 'Lote de donacion de septiembre');
INSERT INTO donacion (id_disposicion, entidad_beneficiaria, nit_beneficiaria)
VALUES (1, 'Fundacion Hogar de Paso Risaralda', '900123456-7');
UPDATE objeto SET id_estado = 4 WHERE id_objeto = 3;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (3, 2, 4, 2, '2026-09-20 10:00:00', 'Plazo vencido sin reclamar: donacion');
COMMIT;

-- Objeto 4 (cuaderno, plazo 30 dias, hallado 2026-08-10): DESTRUCCION
START TRANSACTION;
INSERT INTO disposicion_final (id_disposicion, id_objeto, id_funcionario_autoriza, tipo_disposicion, fecha_disposicion, observaciones)
VALUES (2, 4, 4, 'DESTRUCCION', '2026-09-25 15:00:00', 'Material sin valor de reutilizacion');
INSERT INTO destruccion (id_disposicion, metodo, numero_acta)
VALUES (2, 'Trituracion y reciclaje de papel', 'ACT-DES-2026-014');
UPDATE objeto SET id_estado = 4 WHERE id_objeto = 4;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (4, 2, 4, 4, '2026-09-25 15:00:00', 'Plazo vencido sin reclamar: destruccion');
COMMIT;

-- Objeto 5 (cedula, plazo 30 dias, hallado 2026-08-12): ENTREGA_AUTORIDAD
START TRANSACTION;
INSERT INTO disposicion_final (id_disposicion, id_objeto, id_funcionario_autoriza, tipo_disposicion, fecha_disposicion, observaciones)
VALUES (3, 5, 2, 'ENTREGA_AUTORIDAD', '2026-09-30 11:00:00', 'Documento publico: se remite a la entidad emisora');
INSERT INTO entrega_autoridad (id_disposicion, autoridad, numero_oficio)
VALUES (3, 'Registraduria Nacional del Estado Civil - Pereira', 'OF-OBP-2026-031');
UPDATE objeto SET id_estado = 4 WHERE id_objeto = 5;
INSERT INTO historial_estado (id_objeto, numero_secuencia, id_estado, id_funcionario, fecha_cambio, motivo)
VALUES (5, 2, 4, 2, '2026-09-30 11:00:00', 'Plazo vencido sin reclamar: entrega a autoridad');
COMMIT;

-- -----------------------------------------------------------------------------
-- 7. Reportes de pérdida y cruces (extensión A)
-- -----------------------------------------------------------------------------
START TRANSACTION;

INSERT INTO reporte_perdida (id_reporte, id_persona, id_tipo, id_lugar, id_estado, descripcion, fecha_perdida, fecha_reporte) VALUES
  (1, 7,  1,  1,    3, 'Samsung A54 negro con funda azul',                   '2026-08-04', '2026-08-04 18:00:00'),
  (2, 13, 2,  10,   2, 'Billetera negra con licencia de conduccion',         '2026-10-14', '2026-10-14 20:00:00'),
  (3, 17, 1,  NULL, 2, 'Celular Xiaomi azul, no se donde lo perdi',          '2026-10-06', '2026-10-09 09:00:00'),
  (4, 20, 9,  8,    2, 'Audifonos Sony inalambricos con estuche negro',      '2026-11-05', '2026-11-05 18:30:00'),
  (5, 15, 1,  1,    3, 'Motorola rojo',                                      '2026-10-28', '2026-10-28 14:00:00'),
  (6, 9,  8,  NULL, 1, 'Paraguas rojo plegable',                             '2026-11-01', '2026-11-02 07:00:00'),
  (7, 10, 4,  7,    1, 'Llave de carro Mazda con llavero de Stitch',         '2026-11-02', '2026-11-03 06:30:00'),
  (8, 8,  11, 1,    1, 'Termo gris con calcomania de Star Wars',             '2026-09-19', '2026-09-20 08:00:00');

INSERT INTO coincidencia (id_reporte, id_objeto, id_funcionario, fecha_cruce, resultado, observaciones) VALUES
  (1, 1,  2, '2026-08-05 08:00:00', 'CONFIRMADA', 'Coincide marca, color y lugar'),
  (2, 15, 1, '2026-10-15 09:00:00', 'POSIBLE',    'Coincide marca y lugar; pendiente verificacion'),
  (3, 14, 3, '2026-10-09 10:00:00', 'POSIBLE',    'Mismo modelo y color'),
  (3, 22, 3, '2026-11-11 09:00:00', 'DESCARTADA', 'El color no corresponde'),
  (4, 20, 5, '2026-11-06 08:00:00', 'POSIBLE',    'Coincide marca y estuche'),
  (4, 8,  5, '2026-11-06 08:05:00', 'DESCARTADA', 'Son audifonos de diadema, no inalambricos'),
  (5, 17, 2, '2026-10-29 07:30:00', 'CONFIRMADA', NULL);

COMMIT;

-- -----------------------------------------------------------------------------
-- 8. Jorge Ivan se jubila: queda inactivo. Sus registros históricos se
--    conservan (RN-11), pero ya no puede registrar ni entregar (RN-10).
-- -----------------------------------------------------------------------------
UPDATE funcionario SET activo = 0 WHERE id_persona = 4;
