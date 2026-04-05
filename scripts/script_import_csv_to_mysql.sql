INSTALL mysql;

ATTACH 'host=localhost user=root port=3306 database=sel' AS mysql_sel (TYPE mysql);

INSERT INTO mysql_sel.membre (nom, prenom, date_naissance, adresse, adresse_mail, numero, statut) 
    SELECT nom, prenom, date_naissance, adresse, adresse_mail, numero_telephone, 'non acquitte'
    FROM read_csv("C:\Users\alexa\Desktop\Data\DuckDB\test\membre.csv");