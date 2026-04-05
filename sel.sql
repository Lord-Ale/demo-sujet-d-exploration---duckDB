-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : sam. 28 fév. 2026 à 18:07
-- Version du serveur : 10.4.32-MariaDB
-- Version de PHP : 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `sel`
--

DELIMITER $$
--
-- Procédures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `maj_compte_membres` (IN `id_membre_beneficiaire` INT, IN `id_membre_acteur` INT, IN `temps` FLOAT)   BEGIN
    DECLARE compte_beneficiaire, compte_acteur FLOAT;
    SELECT compte INTO compte_beneficiaire FROM membre WHERE ID_MEMBRE = id_membre_beneficiaire;
    SELECT compte INTO compte_acteur FROM membre WHERE ID_MEMBRE = id_membre_acteur;
    SET compte_beneficiaire = compte_beneficiaire - temps;
    SET compte_acteur = compte_acteur + temps;
    UPDATE membre SET compte = compte_beneficiaire WHERE ID_MEMBRE = id_membre_beneficiaire;
    UPDATE membre SET compte = compte_acteur WHERE ID_MEMBRE = id_membre_acteur;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `maj_etat_membre` (IN `id` INT, IN `new_statut` VARCHAR(20))   BEGIN
    UPDATE membre SET statut = new_statut WHERE ID_MEMBRE = id;
end$$

--
-- Fonctions
--
CREATE DEFINER=`root`@`localhost` FUNCTION `volume_service_periode` (`debut` DATE, `fin` DATE) RETURNS FLOAT DETERMINISTIC BEGIN
    DECLARE volume_temps FLOAT;
    SELECT SUM(transaction.duree_effective) INTO volume_temps FROM transaction WHERE date_realisation > debut AND date_realisation < fin AND validation;
    RETURN volume_temps;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `categorie`
--

CREATE TABLE `categorie` (
  `ID_CATEGORIE` int(11) NOT NULL,
  `description` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure de la table `competence`
--

CREATE TABLE `competence` (
  `ID_COMPETENCE` int(11) NOT NULL,
  `description` varchar(100) NOT NULL,
  `ID_CATEGORIE` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure de la table `inscription`
--

CREATE TABLE `inscription` (
  `ID_INSCRIPTION` int(11) NOT NULL,
  `annee` int(11) NOT NULL,
  `montant` float NOT NULL,
  `date_encaissement` date NOT NULL,
  `ID_MEMBRE` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Déclencheurs `inscription`
--
DELIMITER $$
CREATE TRIGGER `acquittement` AFTER INSERT ON `inscription` FOR EACH ROW BEGIN
    CALL maj_etat_membre(NEW.ID_MEMBRE, 'acquitte');
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `membre`
--

CREATE TABLE `membre` (
  `ID_MEMBRE` int(11) NOT NULL,
  `nom` varchar(50) NOT NULL,
  `prenom` varchar(50) DEFAULT NULL,
  `date_naissance` date DEFAULT NULL,
  `adresse` varchar(100) DEFAULT NULL,
  `adresse_mail` varchar(50) DEFAULT NULL,
  `numero` varchar(20) DEFAULT NULL,
  `compte` float NOT NULL,
  `statut` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Déclencheurs `membre`
--
DELIMITER $$
CREATE TRIGGER `compte_nouveau_membre` BEFORE INSERT ON `membre` FOR EACH ROW BEGIN
    SET NEW.compte = 10;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `proposition`
--

CREATE TABLE `proposition` (
  `ID_PROPOSITION` int(11) NOT NULL,
  `date_debut` date DEFAULT NULL,
  `date_fin` date DEFAULT NULL,
  `description` varchar(100) NOT NULL,
  `tarif` float NOT NULL,
  `ID_MEMBRE` int(11) NOT NULL,
  `ID_COMPETENCE` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure de la table `talent`
--

CREATE TABLE `talent` (
  `ID_MEMBRE` int(11) NOT NULL,
  `ID_COMPETENCE` int(11) NOT NULL,
  `description` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure de la table `transaction`
--

CREATE TABLE `transaction` (
  `ID_TRANSACTION` int(11) NOT NULL,
  `duree_theorique` float DEFAULT NULL,
  `date_previsionelle` date DEFAULT NULL,
  `date_realisation` date DEFAULT NULL,
  `duree_effective` float DEFAULT NULL,
  `etat` varchar(20) NOT NULL,
  `validation` tinyint(1) NOT NULL,
  `ID_MEMBRE_BENEFICIAIRE` int(11) NOT NULL,
  `ID_PROPOSITION` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Déclencheurs `transaction`
--
DELIMITER $$
CREATE TRIGGER `validation_transaction` AFTER UPDATE ON `transaction` FOR EACH ROW BEGIN
    DECLARE id_membre_acteur INT;
    IF NEW.validation THEN
        SELECT proposition.ID_MEMBRE into id_membre_acteur FROM proposition WHERE proposition.ID_PROPOSITION = new.ID_PROPOSITION;
        CALL maj_compte_membres(new.ID_MEMBRE_BENEFICIAIRE, id_membre_acteur, NEW.duree_effective);
    END IF;
end
$$
DELIMITER ;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `categorie`
--
ALTER TABLE `categorie`
  ADD PRIMARY KEY (`ID_CATEGORIE`);

--
-- Index pour la table `competence`
--
ALTER TABLE `competence`
  ADD PRIMARY KEY (`ID_COMPETENCE`),
  ADD KEY `ID_CATEGORIE` (`ID_CATEGORIE`);

--
-- Index pour la table `inscription`
--
ALTER TABLE `inscription`
  ADD PRIMARY KEY (`ID_INSCRIPTION`),
  ADD KEY `ID_MEMBRE` (`ID_MEMBRE`);

--
-- Index pour la table `membre`
--
ALTER TABLE `membre`
  ADD PRIMARY KEY (`ID_MEMBRE`);

--
-- Index pour la table `proposition`
--
ALTER TABLE `proposition`
  ADD PRIMARY KEY (`ID_PROPOSITION`),
  ADD KEY `ID_MEMBRE` (`ID_MEMBRE`),
  ADD KEY `ID_COMPETENCE` (`ID_COMPETENCE`);

--
-- Index pour la table `talent`
--
ALTER TABLE `talent`
  ADD PRIMARY KEY (`ID_MEMBRE`,`ID_COMPETENCE`),
  ADD KEY `ID_COMPETENCE` (`ID_COMPETENCE`);

--
-- Index pour la table `transaction`
--
ALTER TABLE `transaction`
  ADD PRIMARY KEY (`ID_TRANSACTION`),
  ADD KEY `ID_MEMBRE_BENEFICIAIRE` (`ID_MEMBRE_BENEFICIAIRE`),
  ADD KEY `ID_PROPOSITION` (`ID_PROPOSITION`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `categorie`
--
ALTER TABLE `categorie`
  MODIFY `ID_CATEGORIE` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `competence`
--
ALTER TABLE `competence`
  MODIFY `ID_COMPETENCE` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `inscription`
--
ALTER TABLE `inscription`
  MODIFY `ID_INSCRIPTION` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `membre`
--
ALTER TABLE `membre`
  MODIFY `ID_MEMBRE` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `proposition`
--
ALTER TABLE `proposition`
  MODIFY `ID_PROPOSITION` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `transaction`
--
ALTER TABLE `transaction`
  MODIFY `ID_TRANSACTION` int(11) NOT NULL AUTO_INCREMENT;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `competence`
--
ALTER TABLE `competence`
  ADD CONSTRAINT `competence_ibfk_1` FOREIGN KEY (`ID_CATEGORIE`) REFERENCES `categorie` (`ID_CATEGORIE`);

--
-- Contraintes pour la table `inscription`
--
ALTER TABLE `inscription`
  ADD CONSTRAINT `inscription_ibfk_1` FOREIGN KEY (`ID_MEMBRE`) REFERENCES `membre` (`ID_MEMBRE`);

--
-- Contraintes pour la table `proposition`
--
ALTER TABLE `proposition`
  ADD CONSTRAINT `proposition_ibfk_1` FOREIGN KEY (`ID_MEMBRE`) REFERENCES `membre` (`ID_MEMBRE`),
  ADD CONSTRAINT `proposition_ibfk_2` FOREIGN KEY (`ID_COMPETENCE`) REFERENCES `competence` (`ID_COMPETENCE`);

--
-- Contraintes pour la table `talent`
--
ALTER TABLE `talent`
  ADD CONSTRAINT `talent_ibfk_1` FOREIGN KEY (`ID_MEMBRE`) REFERENCES `membre` (`ID_MEMBRE`),
  ADD CONSTRAINT `talent_ibfk_2` FOREIGN KEY (`ID_COMPETENCE`) REFERENCES `competence` (`ID_COMPETENCE`);

--
-- Contraintes pour la table `transaction`
--
ALTER TABLE `transaction`
  ADD CONSTRAINT `transaction_ibfk_1` FOREIGN KEY (`ID_MEMBRE_BENEFICIAIRE`) REFERENCES `membre` (`ID_MEMBRE`),
  ADD CONSTRAINT `transaction_ibfk_2` FOREIGN KEY (`ID_PROPOSITION`) REFERENCES `proposition` (`ID_PROPOSITION`);

DELIMITER $$
--
-- Évènements
--
CREATE DEFINER=`root`@`localhost` EVENT `verif_acquittement` ON SCHEDULE EVERY 1 DAY STARTS '2026-02-28 18:01:10' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN

        DECLARE id INT;
       DECLARE derniere_date DATE;
        DECLARE v_fin BOOLEAN DEFAULT FALSE;
        -- Récupérer les id membres avec les dates les plus récentes d'encaissements
       DECLARE curseur CURSOR FOR SELECT membre.ID_MEMBRE, MAX(date_encaissement) FROM membre JOIN inscription ON membre.ID_MEMBRE = inscription.ID_MEMBRE GROUP BY membre.ID_MEMBRE;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

       OPEN curseur;
       labelcurseur: LOOP
           FETCH curseur INTO id, derniere_date;
           IF v_fin THEN
               LEAVE labelcurseur;
            END IF;
           IF DATE(NOW()) - derniere_date > 1000 THEN -- 1000 correspond à 1 ans
               CALL maj_etat_membre(id, 'non acquitte');
           END IF;
       END LOOP labelcurseur;
       CLOSE curseur;
    END$$

DELIMITER ;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

CREATE TABLE commentaire(
    ID_COMMENTAIRE INT PRIMARY KEY AUTO_INCREMENT,
    ID_TRANSACTION INT,
    ID_MEMBRE INT,
    ID_COMMENTAIRE_REPONDU INT,
    texte VARCHAR(100) NOT NULL,

    FOREIGN KEY (ID_TRANSACTION) REFERENCES transaction(ID_TRANSACTION),
    FOREIGN KEY (ID_COMMENTAIRE_REPONDU) REFERENCES commentaire(ID_COMMENTAIRE),
    FOREIGN KEY (ID_MEMBRE) REFERENCES membre(ID_MEMBRE)
)
