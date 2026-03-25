-- création du schema 
CREATE SCHEMA IF NOT EXISTS bd_matski;
SET search_path = bd_matski;

-- TABLE categorie
CREATE TABLE categorie (
    numcategorie SERIAL PRIMARY KEY,
    cat_numcategorie2 integer REFERENCES categorie(numcategorie),
    libellecategorie varchar(40)
);

-- TABLE typearticle
CREATE TABLE typearticle (
    codetype varchar(3) PRIMARY KEY,
    libelletype varchar(40)
);

-- TABLE etiquette
CREATE TABLE etiquette (
   codeetiquette varchar(3) PRIMARY KEY,
   libelleetiquette varchar(70),
   codetype_tva integer
);

-- TABLE listeprix
CREATE TABLE listeprix (
    codeliste varchar(3) PRIMARY KEY,
    libelleliste varchar(20)
);

-- TABLE article
CREATE TABLE article (
    numarticle SERIAL PRIMARY KEY,
    numcategorie integer NOT NULL REFERENCES categorie(numcategorie),
    codetype varchar(3) NOT NULL REFERENCES typearticle(codetype),
    nomarticle varchar(50),
    referenceinterne varchar(10),
    codebarre varchar(13),
    coutachat numeric(10,2)
    -- prix de vente par liste dans tarifvente
);

-- TABLE client (modifié : plus d'adresses ni de contacts)
CREATE TABLE client (
    numclient SERIAL PRIMARY KEY,
    codeliste varchar(3) NOT NULL REFERENCES listeprix(codeliste),
    codeetiquette varchar(3) NOT NULL REFERENCES etiquette(codeetiquette),
    nomclient varchar(50),
    mailclient varchar(60)
);

-- TABLE adresse (nouvelle, 1:1 avec client)
CREATE TABLE adresse (
    numclient integer PRIMARY KEY REFERENCES client(numclient) ON DELETE CASCADE,
    adresserueclient varchar(50),
    adressecodepostalclient varchar(10),
    adressevilleclient varchar(40),
    adressepaysclient varchar(30)
);

-- TABLE contact (nouvelle, 0..* par client)
CREATE TABLE contact (
    numcontact SERIAL PRIMARY KEY,
    numclient integer NOT NULL REFERENCES client(numclient) ON DELETE CASCADE,
    nomcontact varchar(50) NOT NULL,
    telephonecontact varchar(20),
    fonctioncontact varchar(20)
);

-- TABLE commande
CREATE TABLE commande (
    numcommande SERIAL PRIMARY KEY,
    numclient integer NOT NULL REFERENCES client(numclient),
    datecommande date NOT NULL,
    montantfrais numeric(10,2),
    montantht numeric(10,2),
    montantttc numeric(10,2)
);

-- TABLE detailcommande (ligne de commande)
CREATE TABLE detailcommande (
    numcommande integer NOT NULL REFERENCES commande(numcommande),
    numarticle integer NOT NULL REFERENCES article(numarticle),
    quantitecommandee integer,
    quantitelivree integer,
    PRIMARY KEY (numcommande, numarticle)
);

-- TABLE tarifvente
CREATE TABLE tarifvente (
    numarticle integer NOT NULL REFERENCES article(numarticle),
    codeliste varchar(3) NOT NULL REFERENCES listeprix(codeliste),
    prixvente numeric(10,2),
    PRIMARY KEY (numarticle, codeliste)
);

-- =====================
-- Exemples inserts
-- =====================

INSERT INTO listeprix (codeliste, libelleliste) VALUES
('E','Liste prix euros'), ('D','Liste prix dollars'), ('S','Liste prix special'), ('P','Liste prix promotion');

INSERT INTO etiquette (codeetiquette, libelleetiquette, codetype_tva) VALUES
('FR','Client Francais',1),('GB','Client Anglais',2),('CH','Client Suisse',2),('AT','Client Autrichien',3),('IT','Client Italien',3);

-- Exemple client (sans adresse ni contact)
INSERT INTO client (codeliste, codeetiquette, nomclient, mailclient)
VALUES ('E','FR','GO Sport Agen','gosportA@gmail.fr');

-- Ajouter l'adresse correspondante
INSERT INTO adresse (numclient, adresserueclient, adressecodepostalclient, adressevilleclient, adressepaysclient)
VALUES (1, 'Zac agen Sud', '47000', 'Agen', 'France');

-- Ajouter contacts liés
INSERT INTO contact (numclient, nomcontact, telephonecontact, fonctioncontact)
VALUES
(1, 'Contact1', '043423245476', 'Responsable'),
(1, 'Contact2', '043423245477', 'Commercial');

-- Exemple article
INSERT INTO article (numcategorie, codetype, nomarticle, referenceinterne, codebarre, coutachat)
VALUES (14,'P','SLIDY','PA1236','3245673451456', 3.20);

-- Exemple tarifvente
INSERT INTO tarifvente (numarticle, codeliste, prixvente) VALUES (1,'E',4.50);

-- Exemple commande (numclient référencé)
INSERT INTO commande (numclient, datecommande, montantfrais, montantht, montantttc)
VALUES (1,'2022-07-12',0.00,5195.00,5195.00);

-- Exemple detailcommande
INSERT INTO detailcommande (numcommande, numarticle, quantitecommandee, quantitelivree)
VALUES (1,1,10,10);
