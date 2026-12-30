CREATE DATABASE  IF NOT EXISTS `smart_photo_gallery` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `smart_photo_gallery`;
-- MySQL dump 10.13  Distrib 8.0.36, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: smart_photo_gallery
-- ------------------------------------------------------
-- Server version	8.0.36

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `eventkeywords`
--

DROP TABLE IF EXISTS `eventkeywords`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventkeywords` (
  `EventId` int NOT NULL,
  `KeywordId` int NOT NULL,
  PRIMARY KEY (`EventId`,`KeywordId`),
  KEY `fk_eventkeywords_keyword` (`KeywordId`),
  CONSTRAINT `fk_eventkeywords_event` FOREIGN KEY (`EventId`) REFERENCES `events` (`EventId`) ON DELETE CASCADE,
  CONSTRAINT `fk_eventkeywords_keyword` FOREIGN KEY (`KeywordId`) REFERENCES `keywords` (`KeywordId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `events`
--

DROP TABLE IF EXISTS `events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `events` (
  `EventId` int NOT NULL AUTO_INCREMENT,
  `YearName` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `EventName` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RelativePath` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `LastScannedAt` datetime DEFAULT NULL,
  PRIMARY KEY (`EventId`),
  UNIQUE KEY `uq_event_path` (`RelativePath`(191)),
  KEY `ix_event_name` (`EventName`),
  KEY `ix_event_year` (`YearName`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `facematches`
--

DROP TABLE IF EXISTS `facematches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `facematches` (
  `FaceMatchId` bigint NOT NULL AUTO_INCREMENT,
  `PersonId` int NOT NULL,
  `PhotoId` bigint NOT NULL,
  `PhotoFaceId` bigint NOT NULL,
  `Similarity` double NOT NULL,
  `Reviewed` tinyint(1) NOT NULL DEFAULT '0',
  `Approved` tinyint(1) DEFAULT NULL,
  `CreatedAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`FaceMatchId`),
  UNIQUE KEY `uq_person_photo_face` (`PersonId`,`PhotoFaceId`),
  KEY `ix_match_person` (`PersonId`),
  KEY `fk_matches_photo` (`PhotoId`),
  KEY `fk_matches_face` (`PhotoFaceId`),
  CONSTRAINT `fk_matches_face` FOREIGN KEY (`PhotoFaceId`) REFERENCES `photofaces` (`PhotoFaceId`) ON DELETE CASCADE,
  CONSTRAINT `fk_matches_person` FOREIGN KEY (`PersonId`) REFERENCES `persons` (`PersonId`) ON DELETE CASCADE,
  CONSTRAINT `fk_matches_photo` FOREIGN KEY (`PhotoId`) REFERENCES `photos` (`PhotoId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `keywords`
--

DROP TABLE IF EXISTS `keywords`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `keywords` (
  `KeywordId` int NOT NULL AUTO_INCREMENT,
  `KeywordText` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`KeywordId`),
  UNIQUE KEY `KeywordText` (`KeywordText`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `personfaces`
--

DROP TABLE IF EXISTS `personfaces`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personfaces` (
  `PersonFaceId` bigint NOT NULL AUTO_INCREMENT,
  `PersonId` int NOT NULL,
  `Embedding` longblob NOT NULL,
  `ModelName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`PersonFaceId`),
  KEY `fk_personfaces_person` (`PersonId`),
  CONSTRAINT `fk_personfaces_person` FOREIGN KEY (`PersonId`) REFERENCES `persons` (`PersonId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `persons`
--

DROP TABLE IF EXISTS `persons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `persons` (
  `PersonId` int NOT NULL AUTO_INCREMENT,
  `PersonName` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Designation` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ReferencePhotoPath` varchar(1200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `IsDeleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`PersonId`),
  KEY `ix_person_name` (`PersonName`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `photofaces`
--

DROP TABLE IF EXISTS `photofaces`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `photofaces` (
  `PhotoFaceId` bigint NOT NULL AUTO_INCREMENT,
  `PhotoId` bigint NOT NULL,
  `FaceIndex` int NOT NULL,
  `Embedding` longblob NOT NULL,
  `ModelName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`PhotoFaceId`),
  UNIQUE KEY `uq_photo_face` (`PhotoId`,`FaceIndex`),
  CONSTRAINT `fk_photofaces_photo` FOREIGN KEY (`PhotoId`) REFERENCES `photos` (`PhotoId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2300 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `photokeywords`
--

DROP TABLE IF EXISTS `photokeywords`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `photokeywords` (
  `PhotoId` bigint NOT NULL,
  `KeywordId` int NOT NULL,
  PRIMARY KEY (`PhotoId`,`KeywordId`),
  KEY `fk_photokeywords_keyword` (`KeywordId`),
  CONSTRAINT `fk_photokeywords_keyword` FOREIGN KEY (`KeywordId`) REFERENCES `keywords` (`KeywordId`) ON DELETE CASCADE,
  CONSTRAINT `fk_photokeywords_photo` FOREIGN KEY (`PhotoId`) REFERENCES `photos` (`PhotoId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `photos`
--

DROP TABLE IF EXISTS `photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `photos` (
  `PhotoId` bigint NOT NULL AUTO_INCREMENT,
  `EventId` int NOT NULL,
  `FileName` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RelativePath` varchar(1200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ImageUrl` varchar(1500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `FileSize` bigint DEFAULT NULL,
  `ModifiedAt` datetime DEFAULT NULL,
  `IsFaceIndexed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`PhotoId`),
  UNIQUE KEY `uq_photo_path` (`RelativePath`(191)),
  KEY `ix_photo_event` (`EventId`),
  CONSTRAINT `fk_photos_event` FOREIGN KEY (`EventId`) REFERENCES `events` (`EventId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=377 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-30  4:06:12
