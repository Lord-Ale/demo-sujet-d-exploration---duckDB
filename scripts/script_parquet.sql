.open file.db

COPY sel.competence TO 'parquet/competence.parquet' (FORMAT parquet);
COPY sel.membre TO 'parquet/membre.parquet' (FORMAT parquet);
COPY sel.talent TO 'parquet/talent.parquet' (FORMAT parquet);
COPY sel.proposition TO 'parquet/proposition.parquet' (FORMAT parquet);
COPY sel.transaction TO 'parquet/transaction.parquet' (FORMAT parquet);
COPY sel.categorie TO 'parquet/categorie.parquet' (FORMAT parquet);
COPY sel.commentaire TO 'parquet/commentaire.parquet' (FORMAT parquet);
COPY sel.inscription TO 'parquet/inscription.parquet' (FORMAT parquet);