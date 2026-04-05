INSTALL mysql;

.open file.db

ATTACH 'host=localhost user=root port=3306 database=sel' AS mysql_sel (TYPE mysql);

UPDATE sel.membre
    SET compte = membre.compte + total_gain
    FROM (
        SELECT p.ID_MEMBRE, SUM(t.duree_effective) as total_gain
        FROM sel.transaction t
        JOIN sel.proposition p ON t.ID_PROPOSITION = p.ID_PROPOSITION
        WHERE t.etat = 'realise' AND t.validation = 1
        GROUP BY p.ID_MEMBRE
    ) AS gains
    WHERE membre.ID_MEMBRE = gains.ID_MEMBRE;

UPDATE sel.membre
    SET compte = membre.compte - total_cout
    FROM (
        SELECT ID_MEMBRE_BENEFICIAIRE, SUM(duree_effective) as total_cout
        FROM sel.transaction
        WHERE etat = 'realise' AND validation = 1
        GROUP BY ID_MEMBRE_BENEFICIAIRE
    ) AS depenses
    WHERE membre.ID_MEMBRE = depenses.ID_MEMBRE_BENEFICIAIRE;

CREATE TABLE mysql_sel.sel.temp_membre_updates AS 
    SELECT ID_MEMBRE, compte FROM file.sel.membre;

CALL mysql_execute('mysql_sel', 'UPDATE membre m 
                                 JOIN temp_membre_updates t ON m.ID_MEMBRE = t.ID_MEMBRE 
                                 SET m.compte = t.compte');

DROP TABLE mysql_sel.sel.temp_membre_updates;

