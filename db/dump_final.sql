-- MySQL dump 10.13  Distrib 8.4.9, for Win64 (x86_64)
--
-- Host: localhost    Database: objetos_perdidos
-- ------------------------------------------------------
-- Server version	8.4.9

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `objetos_perdidos`
--

/*!40000 DROP DATABASE IF EXISTS `objetos_perdidos`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `objetos_perdidos` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `objetos_perdidos`;

--
-- Table structure for table `coincidencia`
--

DROP TABLE IF EXISTS `coincidencia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coincidencia` (
  `id_reporte` int unsigned NOT NULL,
  `id_objeto` int unsigned NOT NULL,
  `id_funcionario` int unsigned NOT NULL,
  `fecha_cruce` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `resultado` varchar(12) NOT NULL DEFAULT 'POSIBLE',
  `observaciones` text,
  PRIMARY KEY (`id_reporte`,`id_objeto`),
  KEY `fk_coincidencia_objeto` (`id_objeto`),
  KEY `fk_coincidencia_funcionario` (`id_funcionario`),
  CONSTRAINT `fk_coincidencia_funcionario` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_coincidencia_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_coincidencia_reporte` FOREIGN KEY (`id_reporte`) REFERENCES `reporte_perdida` (`id_reporte`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_coincidencia_resultado` CHECK ((`resultado` in (_utf8mb4'POSIBLE',_utf8mb4'CONFIRMADA',_utf8mb4'DESCARTADA')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coincidencia`
--

LOCK TABLES `coincidencia` WRITE;
/*!40000 ALTER TABLE `coincidencia` DISABLE KEYS */;
INSERT INTO `coincidencia` VALUES (1,1,2,'2026-08-05 08:00:00','CONFIRMADA','Coincide marca, color y lugar'),(2,15,1,'2026-10-15 09:00:00','POSIBLE','Coincide marca y lugar; pendiente verificacion'),(3,14,3,'2026-10-09 10:00:00','POSIBLE','Mismo modelo y color'),(3,22,3,'2026-11-11 09:00:00','DESCARTADA','El color no corresponde'),(4,8,5,'2026-11-06 08:05:00','DESCARTADA','Son audifonos de diadema, no inalambricos'),(4,20,5,'2026-11-06 08:00:00','POSIBLE','Coincide marca y estuche'),(5,17,2,'2026-10-29 07:30:00','CONFIRMADA',NULL);
/*!40000 ALTER TABLE `coincidencia` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_coincidencia_bi` BEFORE INSERT ON `coincidencia` FOR EACH ROW BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: el cruce debe hacerlo un funcionario activo';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `destruccion`
--

DROP TABLE IF EXISTS `destruccion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `destruccion` (
  `id_disposicion` int unsigned NOT NULL,
  `metodo` varchar(80) NOT NULL,
  `numero_acta` varchar(30) NOT NULL,
  PRIMARY KEY (`id_disposicion`),
  UNIQUE KEY `uq_destruccion_acta` (`numero_acta`),
  CONSTRAINT `fk_destruccion_disposicion` FOREIGN KEY (`id_disposicion`) REFERENCES `disposicion_final` (`id_disposicion`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `destruccion`
--

LOCK TABLES `destruccion` WRITE;
/*!40000 ALTER TABLE `destruccion` DISABLE KEYS */;
INSERT INTO `destruccion` VALUES (2,'Trituracion y reciclaje de papel','ACT-DES-2026-014');
/*!40000 ALTER TABLE `destruccion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_destruccion_bi` BEFORE INSERT ON `destruccion` FOR EACH ROW BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'DESTRUCCION') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo DESTRUCCION';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `disposicion_final`
--

DROP TABLE IF EXISTS `disposicion_final`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `disposicion_final` (
  `id_disposicion` int unsigned NOT NULL AUTO_INCREMENT,
  `id_objeto` int unsigned NOT NULL,
  `id_funcionario_autoriza` int unsigned NOT NULL,
  `tipo_disposicion` varchar(20) NOT NULL,
  `fecha_disposicion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `observaciones` text,
  PRIMARY KEY (`id_disposicion`),
  UNIQUE KEY `uq_disposicion_objeto` (`id_objeto`),
  KEY `fk_disposicion_funcionario` (`id_funcionario_autoriza`),
  CONSTRAINT `fk_disposicion_funcionario` FOREIGN KEY (`id_funcionario_autoriza`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_disposicion_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_disposicion_tipo` CHECK ((`tipo_disposicion` in (_utf8mb4'DONACION',_utf8mb4'DESTRUCCION',_utf8mb4'ENTREGA_AUTORIDAD')))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `disposicion_final`
--

LOCK TABLES `disposicion_final` WRITE;
/*!40000 ALTER TABLE `disposicion_final` DISABLE KEYS */;
INSERT INTO `disposicion_final` VALUES (1,3,2,'DONACION','2026-09-20 10:00:00','Lote de donacion de septiembre'),(2,4,4,'DESTRUCCION','2026-09-25 15:00:00','Material sin valor de reutilizacion'),(3,5,2,'ENTREGA_AUTORIDAD','2026-09-30 11:00:00','Documento publico: se remite a la entidad emisora');
/*!40000 ALTER TABLE `disposicion_final` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_disposicion_bi` BEFORE INSERT ON `disposicion_final` FOR EACH ROW BEGIN
  DECLARE v_estado_obj  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_hallazgo    DATETIME DEFAULT NULL;
  DECLARE v_plazo       SMALLINT UNSIGNED DEFAULT NULL;
  DECLARE v_activo      TINYINT DEFAULT NULL;

  SELECT o.id_estado, o.fecha_hallazgo, t.plazo_disposicion_dias
    INTO v_estado_obj, v_hallazgo, v_plazo
    FROM objeto o JOIN tipo_objeto t ON t.id_tipo = o.id_tipo
   WHERE o.id_objeto = NEW.id_objeto;

  IF v_estado_obj <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-25: solo se dispone un objeto DISPONIBLE';
  END IF;

  IF DATE_ADD(v_hallazgo, INTERVAL v_plazo DAY) > NEW.fecha_disposicion THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-25: el plazo de permanencia del tipo de objeto no ha vencido';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_autoriza;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien autoriza debe ser un funcionario activo';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `donacion`
--

DROP TABLE IF EXISTS `donacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `donacion` (
  `id_disposicion` int unsigned NOT NULL,
  `entidad_beneficiaria` varchar(120) NOT NULL,
  `nit_beneficiaria` varchar(20) NOT NULL,
  PRIMARY KEY (`id_disposicion`),
  CONSTRAINT `fk_donacion_disposicion` FOREIGN KEY (`id_disposicion`) REFERENCES `disposicion_final` (`id_disposicion`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `donacion`
--

LOCK TABLES `donacion` WRITE;
/*!40000 ALTER TABLE `donacion` DISABLE KEYS */;
INSERT INTO `donacion` VALUES (1,'Fundacion Hogar de Paso Risaralda','900123456-7');
/*!40000 ALTER TABLE `donacion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_donacion_bi` BEFORE INSERT ON `donacion` FOR EACH ROW BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'DONACION') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo DONACION';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `entrega`
--

DROP TABLE IF EXISTS `entrega`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `entrega` (
  `id_entrega` int unsigned NOT NULL AUTO_INCREMENT,
  `id_objeto` int unsigned NOT NULL,
  `id_reclamacion` int unsigned NOT NULL,
  `id_funcionario_entrega` int unsigned NOT NULL,
  `id_persona_recibe` int unsigned NOT NULL,
  `fecha_entrega` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `observaciones` text,
  PRIMARY KEY (`id_entrega`),
  UNIQUE KEY `uq_entrega_objeto` (`id_objeto`),
  UNIQUE KEY `uq_entrega_reclamacion` (`id_reclamacion`),
  KEY `fk_entrega_reclamacion` (`id_reclamacion`,`id_objeto`),
  KEY `fk_entrega_funcionario` (`id_funcionario_entrega`),
  KEY `fk_entrega_persona` (`id_persona_recibe`),
  CONSTRAINT `fk_entrega_funcionario` FOREIGN KEY (`id_funcionario_entrega`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_entrega_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_entrega_persona` FOREIGN KEY (`id_persona_recibe`) REFERENCES `persona` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_entrega_reclamacion` FOREIGN KEY (`id_reclamacion`, `id_objeto`) REFERENCES `reclamacion` (`id_reclamacion`, `id_objeto`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `entrega`
--

LOCK TABLES `entrega` WRITE;
/*!40000 ALTER TABLE `entrega` DISABLE KEYS */;
INSERT INTO `entrega` VALUES (1,1,2,2,19,'2026-08-07 16:00:00','Recibe la madre del estudiante con autorizacion escrita y copia del documento'),(2,2,3,1,9,'2026-08-06 08:50:00',NULL),(3,6,4,3,8,'2026-09-02 10:35:00',NULL),(4,7,5,1,10,'2026-09-04 09:15:00',NULL),(5,9,6,2,11,'2026-09-12 08:00:00',NULL),(6,12,7,2,12,'2026-10-02 08:10:00',NULL),(7,13,8,1,14,'2026-10-03 08:00:00','Se retira de la caja fuerte'),(8,17,12,2,15,'2026-10-30 08:20:00',NULL),(9,19,14,1,16,'2026-11-06 08:10:00',NULL);
/*!40000 ALTER TABLE `entrega` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_entrega_bi` BEFORE INSERT ON `entrega` FOR EACH ROW BEGIN
  DECLARE v_estado_obj  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_registro    DATETIME DEFAULT NULL;
  DECLARE v_estado_rec  TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_activo      TINYINT DEFAULT NULL;

  SELECT id_estado, fecha_registro INTO v_estado_obj, v_registro
    FROM objeto WHERE id_objeto = NEW.id_objeto;

  IF v_estado_obj IN (3, 4) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-03: el objeto ya fue entregado o dispuesto';
  END IF;
  IF v_estado_obj <> 2 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-03: solo se entrega un objeto EN_VERIFICACION';
  END IF;

  SELECT id_estado INTO v_estado_rec
    FROM reclamacion WHERE id_reclamacion = NEW.id_reclamacion;
  IF IFNULL(v_estado_rec, 0) <> 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-13: solo se entrega con una reclamacion APROBADA';
  END IF;

  IF NEW.fecha_entrega < v_registro THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-05: la fecha de entrega no puede ser anterior a la de registro';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_entrega;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien entrega debe ser un funcionario activo';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `entrega_autoridad`
--

DROP TABLE IF EXISTS `entrega_autoridad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `entrega_autoridad` (
  `id_disposicion` int unsigned NOT NULL,
  `autoridad` varchar(120) NOT NULL,
  `numero_oficio` varchar(30) NOT NULL,
  PRIMARY KEY (`id_disposicion`),
  UNIQUE KEY `uq_entrega_autoridad_oficio` (`numero_oficio`),
  CONSTRAINT `fk_entrega_autoridad_disposicion` FOREIGN KEY (`id_disposicion`) REFERENCES `disposicion_final` (`id_disposicion`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `entrega_autoridad`
--

LOCK TABLES `entrega_autoridad` WRITE;
/*!40000 ALTER TABLE `entrega_autoridad` DISABLE KEYS */;
INSERT INTO `entrega_autoridad` VALUES (3,'Registraduria Nacional del Estado Civil - Pereira','OF-OBP-2026-031');
/*!40000 ALTER TABLE `entrega_autoridad` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_entrega_autoridad_bi` BEFORE INSERT ON `entrega_autoridad` FOR EACH ROW BEGIN
  IF NOT EXISTS (SELECT 1 FROM disposicion_final
                  WHERE id_disposicion = NEW.id_disposicion
                    AND tipo_disposicion = 'ENTREGA_AUTORIDAD') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-27: la disposicion no es de tipo ENTREGA_AUTORIDAD';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `estado_objeto`
--

DROP TABLE IF EXISTS `estado_objeto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estado_objeto` (
  `id_estado` tinyint unsigned NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `descripcion` varchar(200) NOT NULL,
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `uq_estado_objeto_codigo` (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estado_objeto`
--

LOCK TABLES `estado_objeto` WRITE;
/*!40000 ALTER TABLE `estado_objeto` DISABLE KEYS */;
INSERT INTO `estado_objeto` VALUES (1,'DISPONIBLE','Registrado, visible en el catálogo y reclamable'),(2,'EN_VERIFICACION','Un funcionario revisa una reclamación; visible pero no disponible para disposición'),(3,'ENTREGADO','Estado final: entregado a su dueño'),(4,'DISPUESTO','Estado final: donado, destruido o entregado a una autoridad');
/*!40000 ALTER TABLE `estado_objeto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estado_reclamacion`
--

DROP TABLE IF EXISTS `estado_reclamacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estado_reclamacion` (
  `id_estado` tinyint unsigned NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `descripcion` varchar(200) NOT NULL,
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `uq_estado_reclamacion_codigo` (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estado_reclamacion`
--

LOCK TABLES `estado_reclamacion` WRITE;
/*!40000 ALTER TABLE `estado_reclamacion` DISABLE KEYS */;
INSERT INTO `estado_reclamacion` VALUES (1,'PENDIENTE','Presentada, sin revisar'),(2,'EN_VERIFICACION','Un funcionario revisa las respuestas a los rasgos ocultos'),(3,'APROBADA','Propiedad confirmada; habilita la entrega'),(4,'RECHAZADA','Propiedad no demostrada'),(5,'CANCELADA','El reclamante desistió');
/*!40000 ALTER TABLE `estado_reclamacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estado_reporte`
--

DROP TABLE IF EXISTS `estado_reporte`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estado_reporte` (
  `id_estado` tinyint unsigned NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `descripcion` varchar(200) NOT NULL,
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `uq_estado_reporte_codigo` (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estado_reporte`
--

LOCK TABLES `estado_reporte` WRITE;
/*!40000 ALTER TABLE `estado_reporte` DISABLE KEYS */;
INSERT INTO `estado_reporte` VALUES (1,'ABIERTO','Pérdida reportada, sin cruces'),(2,'CON_COINCIDENCIA','Se encontró al menos un objeto posible'),(3,'CERRADO','Objeto recuperado o reporte cerrado por el dueño');
/*!40000 ALTER TABLE `estado_reporte` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `funcionario`
--

DROP TABLE IF EXISTS `funcionario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `funcionario` (
  `id_persona` int unsigned NOT NULL,
  `cargo` varchar(60) NOT NULL,
  `dependencia` varchar(80) NOT NULL,
  `fecha_vinculacion` date NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_persona`),
  CONSTRAINT `fk_funcionario_persona` FOREIGN KEY (`id_persona`) REFERENCES `persona` (`id_persona`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_funcionario_activo` CHECK ((`activo` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `funcionario`
--

LOCK TABLES `funcionario` WRITE;
/*!40000 ALTER TABLE `funcionario` DISABLE KEYS */;
INSERT INTO `funcionario` VALUES (1,'Auxiliar administrativa','Vicerrectoria de Bienestar Universitario','2019-02-01',1),(2,'Coordinador de objetos perdidos','Vicerrectoria de Bienestar Universitario','2015-07-15',1),(3,'Supervisora de vigilancia','Division de Servicios - Seguridad','2018-03-10',1),(4,'Auxiliar administrativo','Vicerrectoria de Bienestar Universitario','2005-01-20',0),(5,'Monitora','Vicerrectoria de Bienestar Universitario','2026-08-01',1);
/*!40000 ALTER TABLE `funcionario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historial_estado`
--

DROP TABLE IF EXISTS `historial_estado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historial_estado` (
  `id_objeto` int unsigned NOT NULL,
  `numero_secuencia` smallint unsigned NOT NULL,
  `id_estado` tinyint unsigned NOT NULL,
  `id_funcionario` int unsigned NOT NULL,
  `fecha_cambio` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `motivo` varchar(200) NOT NULL,
  PRIMARY KEY (`id_objeto`,`numero_secuencia`),
  KEY `fk_historial_estado` (`id_estado`),
  KEY `fk_historial_funcionario` (`id_funcionario`),
  CONSTRAINT `fk_historial_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_objeto` (`id_estado`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_historial_funcionario` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_historial_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_historial_secuencia` CHECK ((`numero_secuencia` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historial_estado`
--

LOCK TABLES `historial_estado` WRITE;
/*!40000 ALTER TABLE `historial_estado` DISABLE KEYS */;
INSERT INTO `historial_estado` VALUES (1,1,1,1,'2026-08-04 11:00:00','Registro del objeto'),(1,2,2,2,'2026-08-05 10:00:00','Inicia verificacion de la reclamacion 1'),(1,3,1,2,'2026-08-05 10:30:00','Reclamacion 1 rechazada; vuelve a disponible'),(1,4,2,2,'2026-08-06 09:00:00','Inicia verificacion de la reclamacion 2'),(1,5,3,2,'2026-08-07 16:00:00','Entregado por la reclamacion 2'),(2,1,1,2,'2026-08-05 14:10:00','Registro del objeto'),(2,2,2,1,'2026-08-06 08:30:00','Inicia verificacion de la reclamacion 3'),(2,3,3,1,'2026-08-06 08:50:00','Entregado por la reclamacion 3'),(3,1,1,4,'2026-08-06 08:00:00','Registro del objeto'),(3,2,4,2,'2026-09-20 10:00:00','Plazo vencido sin reclamar: donacion'),(4,1,1,4,'2026-08-11 08:30:00','Registro del objeto'),(4,2,4,4,'2026-09-25 15:00:00','Plazo vencido sin reclamar: destruccion'),(5,1,1,4,'2026-08-12 12:30:00','Registro del objeto'),(5,2,4,2,'2026-09-30 11:00:00','Plazo vencido sin reclamar: entrega a autoridad'),(6,1,1,3,'2026-09-01 07:45:00','Registro del objeto'),(6,2,2,3,'2026-09-02 10:15:00','Inicia verificacion de la reclamacion 4'),(6,3,3,3,'2026-09-02 10:35:00','Entregado por la reclamacion 4'),(7,1,1,1,'2026-09-03 12:15:00','Registro del objeto'),(7,2,2,1,'2026-09-04 09:00:00','Inicia verificacion de la reclamacion 5'),(7,3,3,1,'2026-09-04 09:15:00','Entregado por la reclamacion 5'),(8,1,1,1,'2026-09-04 08:05:00','Registro del objeto'),(9,1,1,2,'2026-09-10 13:00:00','Registro del objeto'),(9,2,2,2,'2026-09-11 10:00:00','Inicia verificacion de la reclamacion 6'),(9,3,3,2,'2026-09-12 08:00:00','Entregado por la reclamacion 6'),(10,1,1,3,'2026-09-16 07:30:00','Registro del objeto'),(11,1,1,1,'2026-09-20 15:40:00','Registro del objeto'),(12,1,1,2,'2026-10-01 11:00:00','Registro del objeto'),(12,2,2,2,'2026-10-02 08:00:00','Inicia verificacion de la reclamacion 7'),(12,3,3,2,'2026-10-02 08:10:00','Entregado por la reclamacion 7'),(13,1,1,1,'2026-10-02 18:30:00','Registro del objeto'),(13,2,2,1,'2026-10-03 07:30:00','Inicia verificacion de la reclamacion 8'),(13,3,3,1,'2026-10-03 08:00:00','Entregado por la reclamacion 8'),(14,1,1,3,'2026-10-08 07:20:00','Registro del objeto'),(14,2,2,3,'2026-10-09 08:00:00','Inicia verificacion de la reclamacion 9'),(14,3,1,3,'2026-10-09 08:20:00','Reclamacion 9 rechazada; vuelve a disponible'),(15,1,1,1,'2026-10-14 10:00:00','Registro del objeto'),(15,2,2,1,'2026-10-16 09:00:00','Inicia verificacion de la reclamacion 11'),(16,1,1,5,'2026-10-20 13:20:00','Registro del objeto'),(17,1,1,2,'2026-10-28 11:40:00','Registro del objeto'),(17,2,2,2,'2026-10-30 08:00:00','Inicia verificacion de la reclamacion 12'),(17,3,3,2,'2026-10-30 08:20:00','Entregado por la reclamacion 12'),(18,1,1,3,'2026-11-03 07:15:00','Registro del objeto'),(19,1,1,1,'2026-11-05 09:00:00','Registro del objeto'),(19,2,2,1,'2026-11-06 08:00:00','Inicia verificacion de la reclamacion 14'),(19,3,3,1,'2026-11-06 08:10:00','Entregado por la reclamacion 14'),(20,1,1,1,'2026-11-05 10:45:00','Registro del objeto'),(20,2,2,5,'2026-11-06 13:00:00','Inicia verificacion de la reclamacion 15'),(21,1,1,5,'2026-11-05 14:30:00','Registro del objeto'),(22,1,1,3,'2026-11-10 17:00:00','Registro del objeto'),(23,1,1,5,'2026-11-12 10:00:00','Registro del objeto'),(24,1,1,1,'2026-11-14 12:20:00','Registro del objeto'),(25,1,1,2,'2026-11-17 13:30:00','Registro del objeto'),(26,1,1,3,'2026-11-18 18:30:00','Registro del objeto'),(27,1,1,2,'2026-10-15 10:20:00','Registro del objeto'),(28,1,1,1,'2026-09-25 15:00:00','Registro del objeto');
/*!40000 ALTER TABLE `historial_estado` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_historial_bi` BEFORE INSERT ON `historial_estado` FOR EACH ROW BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;
  DECLARE v_estado TINYINT UNSIGNED DEFAULT NULL;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: el cambio de estado debe hacerlo un funcionario activo';
  END IF;

  SELECT id_estado INTO v_estado FROM objeto WHERE id_objeto = NEW.id_objeto;
  IF v_estado IS NOT NULL AND v_estado <> NEW.id_estado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-21: el historial debe registrar el estado actual del objeto';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `lugar`
--

DROP TABLE IF EXISTS `lugar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lugar` (
  `id_lugar` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  `edificio` varchar(60) NOT NULL,
  PRIMARY KEY (`id_lugar`),
  UNIQUE KEY `uq_lugar_nombre_edificio` (`nombre`,`edificio`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lugar`
--

LOCK TABLES `lugar` WRITE;
/*!40000 ALTER TABLE `lugar` DISABLE KEYS */;
INSERT INTO `lugar` VALUES (6,'Auditorio principal','Edificio 1'),(8,'Banos segundo piso','Edificio 3'),(1,'Biblioteca - Sala de estudio 2','Biblioteca'),(2,'Cafeteria central','Edificio 1'),(4,'Coliseo mayor','Coliseo'),(5,'Laboratorio de computo 3','Edificio 5'),(7,'Parqueadero de motos','Porteria principal'),(9,'Plazoleta del lago','Exteriores'),(10,'Salon 101','Edificio 7'),(3,'Salon 205','Edificio 13');
/*!40000 ALTER TABLE `lugar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `objeto`
--

DROP TABLE IF EXISTS `objeto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `objeto` (
  `id_objeto` int unsigned NOT NULL AUTO_INCREMENT,
  `id_tipo` int unsigned NOT NULL,
  `id_lugar` int unsigned NOT NULL,
  `id_estado` tinyint unsigned NOT NULL DEFAULT '1',
  `id_funcionario_registro` int unsigned NOT NULL,
  `descripcion_publica` varchar(200) NOT NULL,
  `descripcion_interna` text NOT NULL,
  `fecha_hallazgo` datetime NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `foto_url` varchar(255) DEFAULT NULL,
  `observaciones` text,
  PRIMARY KEY (`id_objeto`),
  KEY `fk_objeto_tipo` (`id_tipo`),
  KEY `fk_objeto_lugar` (`id_lugar`),
  KEY `fk_objeto_estado` (`id_estado`),
  KEY `fk_objeto_funcionario` (`id_funcionario_registro`),
  CONSTRAINT `fk_objeto_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_objeto` (`id_estado`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_objeto_funcionario` FOREIGN KEY (`id_funcionario_registro`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_objeto_lugar` FOREIGN KEY (`id_lugar`) REFERENCES `lugar` (`id_lugar`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_objeto_tipo` FOREIGN KEY (`id_tipo`) REFERENCES `tipo_objeto` (`id_tipo`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_objeto_fechas` CHECK ((`fecha_hallazgo` <= `fecha_registro`))
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `objeto`
--

LOCK TABLES `objeto` WRITE;
/*!40000 ALTER TABLE `objeto` DISABLE KEYS */;
INSERT INTO `objeto` VALUES (1,1,1,3,1,'Celular de color negro','Samsung Galaxy A54 negro, funda azul oscuro, pantalla sin rayones','2026-08-04 10:15:00','2026-08-04 11:00:00','fotos/obj_001.jpg','Entregado por un estudiante en la recepcion de la biblioteca'),(2,2,2,3,2,'Billetera de cuero cafe','Billetera de cuero cafe marca Velez, con tarjeta debito y efectivo','2026-08-05 13:40:00','2026-08-05 14:10:00','fotos/obj_002.jpg',NULL),(3,8,9,4,4,'Paraguas negro grande','Paraguas negro de golf, mango curvo con cinta roja','2026-08-06 07:30:00','2026-08-06 08:00:00','fotos/obj_003.jpg',NULL),(4,6,3,4,4,'Cuaderno argollado','Cuaderno argollado de 100 hojas con apuntes de calculo integral','2026-08-10 16:20:00','2026-08-11 08:30:00',NULL,'Encontrado por personal de aseo'),(5,3,2,4,4,'Documento de identidad','Cedula de ciudadania amarilla con hologramas','2026-08-12 12:05:00','2026-08-12 12:30:00',NULL,'Documento oficial: si no se reclama se envia a la Registraduria'),(6,4,7,3,3,'Llaves con llavero','Cuatro llaves con llavero UTP y destapador metalico','2026-09-01 07:10:00','2026-09-01 07:45:00','fotos/obj_006.jpg','Halladas por vigilancia en la ronda de la manana'),(7,5,3,3,1,'Calculadora cientifica','Casio fx-991LA plus, iniciales JET en la tapa, sticker amarillo','2026-09-03 11:50:00','2026-09-03 12:15:00','fotos/obj_007.jpg',NULL),(8,9,5,1,1,'Audifonos de diadema azules','JBL Tune 510 azules, almohadilla izquierda faltante','2026-09-03 17:30:00','2026-09-04 08:05:00','fotos/obj_008.jpg',NULL),(9,1,2,3,2,'Celular de color blanco','iPhone 13 blanco, funda transparente con brillos','2026-09-10 12:40:00','2026-09-10 13:00:00','fotos/obj_009.jpg',NULL),(10,7,4,1,3,'Chaqueta impermeable verde','Chaqueta Columbia verde talla M, recibo de matricula en el bolsillo','2026-09-15 19:00:00','2026-09-16 07:30:00','fotos/obj_010.jpg',NULL),(11,11,1,1,1,'Termo gris','Termo Stanley gris de 1 litro con calcomania de Star Wars','2026-09-20 15:15:00','2026-09-20 15:40:00','fotos/obj_011.jpg',NULL),(12,12,6,3,2,'Carne estudiantil','Carne de Ingenieria de Sistemas y Computacion','2026-10-01 10:30:00','2026-10-01 11:00:00',NULL,NULL),(13,10,5,3,1,'Computador portatil gris','Lenovo ThinkPad gris, sticker de Linux, cargador USB-C en el maletin','2026-10-02 18:10:00','2026-10-02 18:30:00','fotos/obj_013.jpg','Guardado en caja fuerte'),(14,1,4,1,3,'Celular de color azul','Xiaomi Redmi Note 12 azul, rayon en la esquina superior','2026-10-07 20:45:00','2026-10-08 07:20:00','fotos/obj_014.jpg',NULL),(15,2,10,2,1,'Billetera negra','Billetera negra marca Velez con licencia de conduccion','2026-10-14 09:30:00','2026-10-14 10:00:00','fotos/obj_015.jpg',NULL),(16,12,2,1,5,'Carne estudiantil','Carne de Licenciatura en Musica','2026-10-20 13:00:00','2026-10-20 13:20:00',NULL,NULL),(17,1,1,3,2,'Celular de color rojo','Motorola Moto G rojo, billete de 2.000 doblado dentro de la funda','2026-10-28 11:15:00','2026-10-28 11:40:00','fotos/obj_017.jpg',NULL),(18,4,7,1,3,'Llaves de carro','Llave de carro Mazda con llavero de Stitch','2026-11-03 06:50:00','2026-11-03 07:15:00','fotos/obj_018.jpg',NULL),(19,12,3,3,1,'Carne estudiantil','Carne de Ingenieria Mecanica','2026-11-05 08:10:00','2026-11-05 09:00:00',NULL,NULL),(20,9,8,2,1,'Audifonos inalambricos negros','Sony WF-1000XM4, estuche negro con iniciales I.M. grabadas','2026-11-05 10:20:00','2026-11-05 10:45:00','fotos/obj_020.jpg',NULL),(21,5,10,1,5,'Calculadora cientifica','Casio fx-570 con el nombre Tomas escrito atras','2026-11-05 14:00:00','2026-11-05 14:30:00','fotos/obj_021.jpg',NULL),(22,1,9,1,3,'Celular de color rosado','Samsung Galaxy A14, funda rosada, fondo de pantalla de un gato','2026-11-10 16:30:00','2026-11-10 17:00:00','fotos/obj_022.jpg',NULL),(23,8,1,1,5,'Paraguas azul','Paraguas azul con mango de madera en forma de baston','2026-11-12 09:40:00','2026-11-12 10:00:00','fotos/obj_023.jpg',NULL),(24,6,3,1,1,'Cuaderno cuadriculado','Cuaderno cuadriculado con apuntes de Bases de Datos','2026-11-14 12:00:00','2026-11-14 12:20:00',NULL,NULL),(25,1,2,1,2,'Celular de color negro','Celular con funda tipo billetera y escudo del Deportivo Pereira','2026-11-17 13:10:00','2026-11-17 13:30:00','fotos/obj_025.jpg',NULL),(26,7,4,1,3,'Gorra blanca','Gorra blanca con el logo de la UTP bordado','2026-11-18 18:00:00','2026-11-18 18:30:00','fotos/obj_026.jpg',NULL),(27,3,6,1,2,'Documento de identidad','Tarjeta de identidad azul de un menor de edad','2026-10-15 10:00:00','2026-10-15 10:20:00',NULL,'Hallada tras un evento de colegios en el auditorio'),(28,6,1,1,1,'Cuaderno de dibujo','Libreta de dibujo con bocetos a lapiz y nombre Sara en la portada','2026-09-25 14:30:00','2026-09-25 15:00:00',NULL,NULL);
/*!40000 ALTER TABLE `objeto` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_objeto_bi` BEFORE INSERT ON `objeto` FOR EACH ROW BEGIN
  DECLARE v_activo TINYINT DEFAULT NULL;

  IF NEW.fecha_hallazgo > NOW() THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-08: la fecha de hallazgo no puede ser futura';
  END IF;

  SELECT activo INTO v_activo
    FROM funcionario WHERE id_persona = NEW.id_funcionario_registro;
  IF IFNULL(v_activo, 0) = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-10: quien registra debe ser un funcionario activo';
  END IF;

  IF NEW.id_estado <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-14: un objeto se registra siempre en estado DISPONIBLE';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_objeto_bu` BEFORE UPDATE ON `objeto` FOR EACH ROW BEGIN
  DECLARE v_n INT DEFAULT 0;

  IF NEW.fecha_hallazgo <> OLD.fecha_hallazgo AND NEW.fecha_hallazgo > NOW() THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-08: la fecha de hallazgo no puede ser futura';
  END IF;

  IF NEW.id_estado <> OLD.id_estado THEN
    IF OLD.id_estado IN (3, 4) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-14: ENTREGADO y DISPUESTO son estados finales';
    END IF;

    IF NOT ((OLD.id_estado = 1 AND NEW.id_estado = 2)
         OR (OLD.id_estado = 2 AND NEW.id_estado = 1)
         OR (OLD.id_estado = 2 AND NEW.id_estado = 3)
         OR (OLD.id_estado = 1 AND NEW.id_estado = 4)) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-14: transicion de estado del objeto no permitida';
    END IF;

    IF NEW.id_estado = 2 THEN
      SELECT COUNT(*) INTO v_n FROM reclamacion
       WHERE id_objeto = NEW.id_objeto AND id_estado = 2;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: no hay una reclamacion EN_VERIFICACION para este objeto';
      END IF;
    END IF;

    IF NEW.id_estado = 1 THEN
      SELECT COUNT(*) INTO v_n FROM reclamacion
       WHERE id_objeto = NEW.id_objeto AND id_estado IN (2, 3);
      IF v_n > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: el objeto aun tiene una reclamacion en verificacion o aprobada';
      END IF;
    END IF;

    IF NEW.id_estado = 3 THEN
      SELECT COUNT(*) INTO v_n FROM entrega WHERE id_objeto = NEW.id_objeto;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-06: no se puede marcar ENTREGADO sin registrar la entrega';
      END IF;
    END IF;

    IF NEW.id_estado = 4 THEN
      SELECT COUNT(*) INTO v_n FROM disposicion_final WHERE id_objeto = NEW.id_objeto;
      IF v_n = 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-14: no se puede marcar DISPUESTO sin registrar la disposicion';
      END IF;
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `persona`
--

DROP TABLE IF EXISTS `persona`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `persona` (
  `id_persona` int unsigned NOT NULL AUTO_INCREMENT,
  `tipo_documento` char(2) NOT NULL,
  `numero_documento` varchar(20) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `correo` varchar(120) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id_persona`),
  UNIQUE KEY `uq_persona_documento` (`tipo_documento`,`numero_documento`),
  UNIQUE KEY `uq_persona_correo` (`correo`),
  CONSTRAINT `chk_persona_correo` CHECK ((`correo` like _utf8mb4'%_@_%._%')),
  CONSTRAINT `chk_persona_tipo_doc` CHECK ((`tipo_documento` in (_utf8mb4'CC',_utf8mb4'TI',_utf8mb4'CE',_utf8mb4'PA')))
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `persona`
--

LOCK TABLES `persona` WRITE;
/*!40000 ALTER TABLE `persona` DISABLE KEYS */;
INSERT INTO `persona` VALUES (1,'CC','42110987','Laura','Gomez Rios','laura.gomez@utp.edu.co','3104567890'),(2,'CC','10034567','Carlos Andres','Mejia Salazar','carlos.mejia@utp.edu.co','3112345678'),(3,'CC','42789012','Diana Marcela','Ospina Duque','diana.ospina@utp.edu.co','3201234567'),(4,'CC','10012345','Jorge Ivan','Restrepo Gil','jorge.restrepo@utp.edu.co',NULL),(5,'CC','1088456123','Valentina','Cardona Lopez','valentina.cardona@utp.edu.co','3157654321'),(6,'CC','1088234567','Ana Maria','Ruiz Bedoya','ana.ruiz@utp.edu.co','3001112233'),(7,'CC','1093345678','Pedro','Diaz Londono','pedro.diaz@utp.edu.co','3002223344'),(8,'CC','1088567890','Santiago','Henao Valencia','santiago.henao@utp.edu.co','3003334455'),(9,'CC','1004678901','Camila','Arango Mesa','camila.arango@utp.edu.co','3004445566'),(10,'CC','1088789012','Juan Esteban','Toro Ramirez','juan.toro@utp.edu.co','3005556677'),(11,'CC','1112890123','Mariana','Zapata Correa','mariana.zapata@utp.edu.co','3006667788'),(12,'TI','1088901234','Daniel','Giraldo Patino','daniel.giraldo@utp.edu.co','3007778899'),(13,'CC','1089012345','Luisa Fernanda','Castano Rojas','luisa.castano@utp.edu.co','3008889900'),(14,'CC','10123456','Hernan','Velez Arias','hernan.velez@utp.edu.co','3109990011'),(15,'CC','1088112233','Sofia','Marin Osorio','sofia.marin@utp.edu.co','3011234567'),(16,'CC','1088223344','Andres Felipe','Osorio Grajales','andres.osorio@utp.edu.co','3012345678'),(17,'CC','42334455','Natalia','Quintero Franco','natalia.quintero@utp.edu.co','3013456789'),(18,'CE','845123','Mateo','Rendon Silva','mateo.rendon@gmail.com','3014567890'),(19,'CC','24556677','Gloria Patricia','Londono Arias','gloria.londono@gmail.com','3015678901'),(20,'CC','1088334455','Isabella','Montoya Ruiz','isabella.montoya@utp.edu.co','3016789012');
/*!40000 ALTER TABLE `persona` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rasgo_oculto`
--

DROP TABLE IF EXISTS `rasgo_oculto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rasgo_oculto` (
  `id_objeto` int unsigned NOT NULL,
  `numero_rasgo` tinyint unsigned NOT NULL,
  `pregunta` varchar(200) NOT NULL,
  `respuesta_secreta` varchar(150) NOT NULL,
  PRIMARY KEY (`id_objeto`,`numero_rasgo`),
  CONSTRAINT `fk_rasgo_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_rasgo_numero` CHECK ((`numero_rasgo` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rasgo_oculto`
--

LOCK TABLES `rasgo_oculto` WRITE;
/*!40000 ALTER TABLE `rasgo_oculto` DISABLE KEYS */;
INSERT INTO `rasgo_oculto` VALUES (1,1,'Que imagen tiene de fondo de pantalla?','Un perro labrador'),(1,2,'Que tiene pegado detras de la funda?','Una calcomania de la UTP'),(2,1,'Que tarjeta tiene adentro?','Tarjeta debito Bancolombia'),(2,2,'Cuanto efectivo habia aproximadamente?','Unos 50.000 pesos'),(3,1,'Que tiene amarrado en el mango?','Una cinta roja'),(4,1,'De que materia son los apuntes?','Calculo integral'),(4,2,'Que nombre esta escrito en la primera hoja?','Esteban'),(5,1,'Cual es el numero del documento?','1088345678'),(6,1,'Cuantas llaves tiene el llavero?','Cuatro'),(6,2,'Que otro objeto cuelga del llavero?','Un destapador'),(7,1,'Que tiene escrito en la tapa?','Las iniciales JET'),(7,2,'De que color es el sticker de atras?','Amarillo'),(8,1,'Que le falta a uno de los audifonos?','La almohadilla izquierda'),(9,1,'Que imagen tiene en la pantalla de bloqueo?','Una playa'),(9,2,'Como es la funda?','Transparente con brillos'),(10,1,'Que hay en el bolsillo interior?','Un recibo de matricula'),(10,2,'Que talla es?','M'),(11,1,'Que calcomania tiene?','Una de Star Wars'),(12,1,'Que programa aparece en el carne?','Ingenieria de Sistemas y Computacion'),(13,1,'Que usuario aparece en la pantalla de inicio?','hvelez'),(13,2,'Que calcomania tiene en la tapa?','El logo de Linux'),(13,3,'Que hay en el bolsillo del maletin?','Un cargador USB-C'),(14,1,'Que fondo de pantalla tiene?','Un atardecer'),(14,2,'Que dano visible tiene la pantalla?','Un rayon en la esquina superior'),(15,1,'Que documento tiene adentro?','Licencia de conduccion'),(15,2,'De que marca es?','Velez'),(16,1,'Que programa aparece en el carne?','Licenciatura en Musica'),(17,1,'Que fondo de pantalla tiene?','Una foto familiar'),(17,2,'Que hay dentro de la funda?','Un billete de 2.000'),(18,1,'De que marca es el carro?','Mazda'),(18,2,'Que llavero tiene?','Un muneco de Stitch'),(19,1,'Que programa aparece en el carne?','Ingenieria Mecanica'),(20,1,'De que color es el estuche?','Negro'),(20,2,'Que tiene grabado el estuche?','Las iniciales I.M.'),(21,1,'Que nombre esta escrito atras?','Tomas'),(22,1,'Que fondo de pantalla tiene?','Un gato'),(22,2,'De que color es la funda?','Rosada'),(23,1,'Como es el mango?','De madera en forma de baston'),(24,1,'De que materia son los apuntes?','Bases de Datos'),(25,1,'Que imagen tiene la funda?','El escudo del Deportivo Pereira'),(25,2,'Que hay en el compartimento de la funda?','Un carne'),(26,1,'Que logo tiene bordado?','El de la UTP'),(27,1,'Que nombre aparece en el documento?','Martin'),(28,1,'Que nombre esta en la portada?','Sara');
/*!40000 ALTER TABLE `rasgo_oculto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reclamacion`
--

DROP TABLE IF EXISTS `reclamacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reclamacion` (
  `id_reclamacion` int unsigned NOT NULL AUTO_INCREMENT,
  `id_objeto` int unsigned NOT NULL,
  `id_persona` int unsigned NOT NULL,
  `id_estado` tinyint unsigned NOT NULL DEFAULT '1',
  `id_funcionario_verifica` int unsigned DEFAULT NULL,
  `fecha_solicitud` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `informacion_verificacion` text NOT NULL,
  `observaciones` text,
  `fecha_resolucion` datetime DEFAULT NULL,
  `aprobada_objeto` int unsigned GENERATED ALWAYS AS (if((`id_estado` = 3),`id_objeto`,NULL)) STORED,
  PRIMARY KEY (`id_reclamacion`),
  UNIQUE KEY `uq_reclamacion_objeto` (`id_reclamacion`,`id_objeto`),
  UNIQUE KEY `uq_reclamacion_aprobada` (`aprobada_objeto`),
  KEY `fk_reclamacion_objeto` (`id_objeto`),
  KEY `fk_reclamacion_persona` (`id_persona`),
  KEY `fk_reclamacion_estado` (`id_estado`),
  KEY `fk_reclamacion_funcionario` (`id_funcionario_verifica`),
  CONSTRAINT `fk_reclamacion_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_reclamacion` (`id_estado`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_reclamacion_funcionario` FOREIGN KEY (`id_funcionario_verifica`) REFERENCES `funcionario` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_reclamacion_objeto` FOREIGN KEY (`id_objeto`) REFERENCES `objeto` (`id_objeto`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_reclamacion_persona` FOREIGN KEY (`id_persona`) REFERENCES `persona` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_reclamacion_fechas` CHECK (((`fecha_resolucion` is null) or (`fecha_resolucion` >= `fecha_solicitud`))),
  CONSTRAINT `chk_reclamacion_resuelta` CHECK (((`id_estado` not in (3,4)) or ((`id_funcionario_verifica` is not null) and (`fecha_resolucion` is not null))))
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reclamacion`
--

LOCK TABLES `reclamacion` WRITE;
/*!40000 ALTER TABLE `reclamacion` DISABLE KEYS */;
INSERT INTO `reclamacion` (`id_reclamacion`, `id_objeto`, `id_persona`, `id_estado`, `id_funcionario_verifica`, `fecha_solicitud`, `informacion_verificacion`, `observaciones`, `fecha_resolucion`) VALUES (1,1,6,4,2,'2026-08-05 09:00:00','Perdi un celular Samsung negro en la biblioteca el lunes en la manana','Ninguna respuesta coincide con los rasgos ocultos','2026-08-05 10:30:00'),(2,1,7,3,2,'2026-08-06 08:00:00','Es mi Samsung A54, lo deje cargando en la sala 2 de la biblioteca. Tengo la factura','Respuestas correctas y presenta factura de compra','2026-08-06 09:20:00'),(3,2,9,3,1,'2026-08-05 16:00:00','Billetera cafe Velez con mi tarjeta debito, la deje en la cafeteria al almorzar','Coinciden la tarjeta y el monto','2026-08-06 08:45:00'),(4,6,8,3,3,'2026-09-02 10:00:00','Son las llaves de mi casa, se me cayeron al parquear la moto',NULL,'2026-09-02 10:30:00'),(5,7,10,3,1,'2026-09-04 08:30:00','Calculadora Casio con mis iniciales en la tapa, la olvide en el salon 205',NULL,'2026-09-04 09:10:00'),(6,9,11,3,2,'2026-09-11 09:15:00','iPhone 13 blanco con funda de brillos, lo deje en una mesa de la cafeteria','Desbloquea el equipo frente al funcionario','2026-09-11 10:20:00'),(7,12,12,3,2,'2026-10-02 07:40:00','Es mi carne, lo perdi en la charla del auditorio','La foto del carne corresponde al reclamante','2026-10-02 08:05:00'),(8,13,14,3,1,'2026-10-02 19:00:00','Mi portatil Lenovo de trabajo, lo deje en el laboratorio 3 despues de clase','Inicia sesion en el equipo frente al funcionario','2026-10-03 07:50:00'),(9,14,18,4,3,'2026-10-08 10:00:00','Perdi un celular azul en un partido en el coliseo','No conoce el fondo de pantalla ni el dano de la pantalla','2026-10-09 08:20:00'),(10,14,17,1,NULL,'2026-11-15 11:00:00','Creo que es mi Redmi azul, lo perdi a comienzos de octubre en el coliseo',NULL,NULL),(11,15,13,2,1,'2026-10-16 08:00:00','Billetera negra Velez con mi licencia de conduccion, la perdi en el salon 101',NULL,NULL),(12,17,15,3,2,'2026-10-29 08:00:00','Motorola rojo, lo deje en la biblioteca. Tiene un billete doblado en la funda',NULL,'2026-10-30 08:15:00'),(13,18,10,1,NULL,'2026-11-04 09:30:00','Son las llaves de mi carro Mazda, llavero de Stitch',NULL,NULL),(14,19,16,3,1,'2026-11-06 07:50:00','Mi carne de Ingenieria Mecanica, se me cayo en el salon 205',NULL,'2026-11-06 08:05:00'),(15,20,20,2,5,'2026-11-06 12:00:00','Mis audifonos Sony, estuche negro con mis iniciales',NULL,NULL),(16,22,9,5,NULL,'2026-11-11 08:00:00','Creo que es mi celular rosado','La reclamante encontro su celular en casa','2026-11-12 07:30:00'),(17,25,12,1,NULL,'2026-11-18 09:00:00','Celular negro con funda del Deportivo Pereira, lo deje en la cafeteria',NULL,NULL),(18,23,5,1,NULL,'2026-11-13 12:30:00','Paraguas azul con mango de madera, lo deje en la biblioteca',NULL,NULL),(19,17,18,4,2,'2026-10-29 15:00:00','Perdi un celular rojo en la biblioteca','Objeto entregado a otra reclamante con propiedad verificada','2026-10-30 08:20:00');
/*!40000 ALTER TABLE `reclamacion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_reclamacion_bi` BEFORE INSERT ON `reclamacion` FOR EACH ROW BEGIN
  DECLARE v_estado    TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_registro  DATETIME DEFAULT NULL;

  SELECT id_estado, fecha_registro INTO v_estado, v_registro
    FROM objeto WHERE id_objeto = NEW.id_objeto;

  IF v_estado IN (3, 4) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-04: no se aceptan reclamaciones sobre un objeto entregado o dispuesto';
  END IF;

  IF NEW.id_estado <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-15: una reclamacion se registra siempre en estado PENDIENTE';
  END IF;

  IF v_registro IS NOT NULL AND NEW.fecha_solicitud < v_registro THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-22: la solicitud no puede ser anterior al registro del objeto';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017*/ /*!50003 TRIGGER `trg_reclamacion_bu` BEFORE UPDATE ON `reclamacion` FOR EACH ROW BEGIN
  DECLARE v_activo       TINYINT DEFAULT NULL;
  DECLARE v_estado_obj   TINYINT UNSIGNED DEFAULT NULL;
  DECLARE v_rasgos       INT DEFAULT 0;
  DECLARE v_coinciden    INT DEFAULT 0;

  IF NEW.id_objeto <> OLD.id_objeto OR NEW.id_persona <> OLD.id_persona THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-19: no se puede cambiar el objeto ni la persona de una reclamacion';
  END IF;

  IF NEW.id_estado <> OLD.id_estado THEN
    IF NOT ((OLD.id_estado = 1 AND NEW.id_estado IN (2, 4, 5))
         OR (OLD.id_estado = 2 AND NEW.id_estado IN (3, 4, 5))) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-15: transicion de estado de la reclamacion no permitida';
    END IF;

    IF NEW.id_estado = 2 THEN
      SELECT id_estado INTO v_estado_obj FROM objeto WHERE id_objeto = NEW.id_objeto;
      IF v_estado_obj <> 1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-15: solo se verifica una reclamacion a la vez y con el objeto DISPONIBLE';
      END IF;
    END IF;

    IF NEW.id_estado = 3 THEN
      SELECT COUNT(*) INTO v_rasgos
        FROM rasgo_oculto WHERE id_objeto = NEW.id_objeto;
      SELECT COUNT(*) INTO v_coinciden
        FROM respuesta_rasgo
       WHERE id_reclamacion = NEW.id_reclamacion AND coincide = 1;
      IF v_coinciden < v_rasgos THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'RN-18: para aprobar, todas las respuestas a los rasgos ocultos deben coincidir';
      END IF;
    END IF;
  END IF;

  IF NEW.id_funcionario_verifica IS NOT NULL
     AND NOT (NEW.id_funcionario_verifica <=> OLD.id_funcionario_verifica) THEN
    SELECT activo INTO v_activo
      FROM funcionario WHERE id_persona = NEW.id_funcionario_verifica;
    IF IFNULL(v_activo, 0) = 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: quien verifica debe ser un funcionario activo';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `reporte_perdida`
--

DROP TABLE IF EXISTS `reporte_perdida`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reporte_perdida` (
  `id_reporte` int unsigned NOT NULL AUTO_INCREMENT,
  `id_persona` int unsigned NOT NULL,
  `id_tipo` int unsigned NOT NULL,
  `id_lugar` int unsigned DEFAULT NULL,
  `id_estado` tinyint unsigned NOT NULL DEFAULT '1',
  `descripcion` text NOT NULL,
  `fecha_perdida` date NOT NULL,
  `fecha_reporte` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_reporte`),
  KEY `fk_reporte_persona` (`id_persona`),
  KEY `fk_reporte_tipo` (`id_tipo`),
  KEY `fk_reporte_lugar` (`id_lugar`),
  KEY `fk_reporte_estado` (`id_estado`),
  CONSTRAINT `fk_reporte_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_reporte` (`id_estado`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_reporte_lugar` FOREIGN KEY (`id_lugar`) REFERENCES `lugar` (`id_lugar`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_reporte_persona` FOREIGN KEY (`id_persona`) REFERENCES `persona` (`id_persona`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_reporte_tipo` FOREIGN KEY (`id_tipo`) REFERENCES `tipo_objeto` (`id_tipo`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_reporte_fechas` CHECK ((`fecha_perdida` <= `fecha_reporte`))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reporte_perdida`
--

LOCK TABLES `reporte_perdida` WRITE;
/*!40000 ALTER TABLE `reporte_perdida` DISABLE KEYS */;
INSERT INTO `reporte_perdida` VALUES (1,7,1,1,3,'Samsung A54 negro con funda azul','2026-08-04','2026-08-04 18:00:00'),(2,13,2,10,2,'Billetera negra con licencia de conduccion','2026-10-14','2026-10-14 20:00:00'),(3,17,1,NULL,2,'Celular Xiaomi azul, no se donde lo perdi','2026-10-06','2026-10-09 09:00:00'),(4,20,9,8,2,'Audifonos Sony inalambricos con estuche negro','2026-11-05','2026-11-05 18:30:00'),(5,15,1,1,3,'Motorola rojo','2026-10-28','2026-10-28 14:00:00'),(6,9,8,NULL,1,'Paraguas rojo plegable','2026-11-01','2026-11-02 07:00:00'),(7,10,4,7,1,'Llave de carro Mazda con llavero de Stitch','2026-11-02','2026-11-03 06:30:00'),(8,8,11,1,1,'Termo gris con calcomania de Star Wars','2026-09-19','2026-09-20 08:00:00');
/*!40000 ALTER TABLE `reporte_perdida` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `respuesta_rasgo`
--

DROP TABLE IF EXISTS `respuesta_rasgo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `respuesta_rasgo` (
  `id_reclamacion` int unsigned NOT NULL,
  `numero_rasgo` tinyint unsigned NOT NULL,
  `id_objeto` int unsigned NOT NULL,
  `respuesta_dada` varchar(150) NOT NULL,
  `coincide` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id_reclamacion`,`numero_rasgo`),
  KEY `fk_respuesta_reclamacion` (`id_reclamacion`,`id_objeto`),
  KEY `fk_respuesta_rasgo` (`id_objeto`,`numero_rasgo`),
  CONSTRAINT `fk_respuesta_rasgo` FOREIGN KEY (`id_objeto`, `numero_rasgo`) REFERENCES `rasgo_oculto` (`id_objeto`, `numero_rasgo`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_respuesta_reclamacion` FOREIGN KEY (`id_reclamacion`, `id_objeto`) REFERENCES `reclamacion` (`id_reclamacion`, `id_objeto`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_respuesta_coincide` CHECK (((`coincide` is null) or (`coincide` in (0,1))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `respuesta_rasgo`
--

LOCK TABLES `respuesta_rasgo` WRITE;
/*!40000 ALTER TABLE `respuesta_rasgo` DISABLE KEYS */;
INSERT INTO `respuesta_rasgo` VALUES (1,1,1,'Una foto de la playa',0),(1,2,1,'No tiene nada pegado',0),(2,1,1,'Mi perro, un labrador',1),(2,2,1,'Un sticker de la UTP',1),(3,1,2,'Tarjeta debito de Bancolombia',1),(3,2,2,'Como 50 mil pesos',1),(4,1,6,'Cuatro llaves',1),(4,2,6,'Un destapador de botellas',1),(5,1,7,'Mis iniciales, JET',1),(5,2,7,'Amarillo',1),(6,1,9,'Una playa',1),(6,2,9,'Transparente con brillitos',1),(7,1,12,'Ingenieria de Sistemas',1),(8,1,13,'hvelez',1),(8,2,13,'El pinguino de Linux',1),(8,3,13,'Un cargador',1),(9,1,14,'Un paisaje de montanas',0),(9,2,14,'No recuerdo',0),(10,1,14,'Un atardecer en la playa',NULL),(10,2,14,'Tiene un rayon arriba',NULL),(11,1,15,'Mi licencia de conduccion',1),(11,2,15,'Velez',NULL),(12,1,17,'Una foto con mi familia',1),(12,2,17,'Un billete de dos mil',1),(13,1,18,'Mazda',NULL),(13,2,18,'Stitch',NULL),(14,1,19,'Ingenieria Mecanica',1),(15,1,20,'Negro',1),(15,2,20,'I.M.',NULL),(16,1,22,'Un gato',NULL),(16,2,22,'Rosada',NULL),(17,1,25,'El escudo del Pereira',NULL),(17,2,25,'Si, ahi guardo el carne',NULL),(18,1,23,'El mango es de madera',NULL),(19,1,17,'Un paisaje',NULL),(19,2,17,'No se',NULL);
/*!40000 ALTER TABLE `respuesta_rasgo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitante`
--

DROP TABLE IF EXISTS `solicitante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `solicitante` (
  `id_persona` int unsigned NOT NULL,
  `codigo_institucional` varchar(15) DEFAULT NULL,
  `programa` varchar(100) DEFAULT NULL,
  `vinculo` varchar(15) NOT NULL,
  PRIMARY KEY (`id_persona`),
  UNIQUE KEY `uq_solicitante_codigo` (`codigo_institucional`),
  CONSTRAINT `fk_solicitante_persona` FOREIGN KEY (`id_persona`) REFERENCES `persona` (`id_persona`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_solicitante_vinculo` CHECK ((`vinculo` in (_utf8mb4'ESTUDIANTE',_utf8mb4'DOCENTE',_utf8mb4'ADMINISTRATIVO',_utf8mb4'EXTERNO')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitante`
--

LOCK TABLES `solicitante` WRITE;
/*!40000 ALTER TABLE `solicitante` DISABLE KEYS */;
INSERT INTO `solicitante` VALUES (5,'2023110045','Ingenieria Industrial','ESTUDIANTE'),(6,'2022110112','Ingenieria de Sistemas y Computacion','ESTUDIANTE'),(7,'2024110230','Ingenieria Electrica','ESTUDIANTE'),(8,'2021110078','Ingenieria Mecanica','ESTUDIANTE'),(9,'2023110301','Medicina','ESTUDIANTE'),(10,'2022110415','Ingenieria Fisica','ESTUDIANTE'),(11,'2024110522','Administracion Ambiental','ESTUDIANTE'),(12,'2025110609','Ingenieria de Sistemas y Computacion','ESTUDIANTE'),(13,'2021110733','Licenciatura en Musica','ESTUDIANTE'),(14,'D-0451','Facultad de Ingenierias','DOCENTE'),(15,'2023110866','Quimica Industrial','ESTUDIANTE'),(16,'2022110947','Ingenieria Mecanica','ESTUDIANTE'),(17,'A-0233','Division de Biblioteca','ADMINISTRATIVO'),(18,NULL,NULL,'EXTERNO'),(20,'2024111020','Diseno Industrial','ESTUDIANTE');
/*!40000 ALTER TABLE `solicitante` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tipo_objeto`
--

DROP TABLE IF EXISTS `tipo_objeto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tipo_objeto` (
  `id_tipo` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `plazo_disposicion_dias` smallint unsigned NOT NULL,
  PRIMARY KEY (`id_tipo`),
  UNIQUE KEY `uq_tipo_objeto_nombre` (`nombre`),
  CONSTRAINT `chk_tipo_plazo` CHECK ((`plazo_disposicion_dias` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tipo_objeto`
--

LOCK TABLES `tipo_objeto` WRITE;
/*!40000 ALTER TABLE `tipo_objeto` DISABLE KEYS */;
INSERT INTO `tipo_objeto` VALUES (1,'Celular',90),(2,'Billetera',60),(3,'Documento de identidad',30),(4,'Llaves',60),(5,'Calculadora',60),(6,'Cuaderno',30),(7,'Prenda de vestir',45),(8,'Paraguas',30),(9,'Audifonos',60),(10,'Computador portatil',120),(11,'Botella o termo',30),(12,'Carne estudiantil',30);
/*!40000 ALTER TABLE `tipo_objeto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_catalogo_publico`
--

DROP TABLE IF EXISTS `v_catalogo_publico`;
/*!50001 DROP VIEW IF EXISTS `v_catalogo_publico`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_catalogo_publico` AS SELECT 
 1 AS `id_objeto`,
 1 AS `tipo`,
 1 AS `descripcion_publica`,
 1 AS `fecha_hallazgo`,
 1 AS `lugar`,
 1 AS `edificio`,
 1 AS `foto_url`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'objetos_perdidos'
--

--
-- Dumping routines for database 'objetos_perdidos'
--

--
-- Current Database: `objetos_perdidos`
--

USE `objetos_perdidos`;

--
-- Final view structure for view `v_catalogo_publico`
--

/*!50001 DROP VIEW IF EXISTS `v_catalogo_publico`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_catalogo_publico` AS select `o`.`id_objeto` AS `id_objeto`,`t`.`nombre` AS `tipo`,`o`.`descripcion_publica` AS `descripcion_publica`,`o`.`fecha_hallazgo` AS `fecha_hallazgo`,`l`.`nombre` AS `lugar`,`l`.`edificio` AS `edificio`,`o`.`foto_url` AS `foto_url`,`e`.`codigo` AS `estado` from (((`objeto` `o` join `tipo_objeto` `t` on((`t`.`id_tipo` = `o`.`id_tipo`))) join `lugar` `l` on((`l`.`id_lugar` = `o`.`id_lugar`))) join `estado_objeto` `e` on((`e`.`id_estado` = `o`.`id_estado`))) where (`o`.`id_estado` in (1,2)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed
