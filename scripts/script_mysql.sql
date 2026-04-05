INSTALL mysql;

ATTACH 'host=localhost user=root port=3306 database=sel' AS mysql_sel (TYPE mysql);
ATTACH 'file.db' AS file_db;

COPY FROM DATABASE mysql_sel TO file_db;