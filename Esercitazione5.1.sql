-- ========================================================================
-- 1. CREAZIONE STRUTTURA DEL DATABASE DI ESEMPIO 
-- ========================================================================
CREATE DATABASE IF NOT EXISTS negozio_viste;
USE negozio_viste;

-- Tabelle per la dimensione Prodotto
CREATE TABLE IF NOT EXISTS categorie (
    CategoriaID INT PRIMARY KEY AUTO_INCREMENT,
    NomeCategoria VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS sottocategorie (
    SottocategoriaID INT PRIMARY KEY AUTO_INCREMENT,
    NomeSottocategoria VARCHAR(50) NOT NULL,
    CategoriaID INT,
    FOREIGN KEY (CategoriaID) REFERENCES categorie(CategoriaID)
);

CREATE TABLE IF NOT EXISTS prodotti (
    ProdottoID INT PRIMARY KEY AUTO_INCREMENT,
    NomeProdotto VARCHAR(100) NOT NULL,
    SottocategoriaID INT,
    FOREIGN KEY (SottocategoriaID) REFERENCES sottocategorie(SottocategoriaID)
);

-- Tabelle per la dimensione Reseller
CREATE TABLE IF NOT EXISTS regioni (
    RegioneID INT PRIMARY KEY AUTO_INCREMENT,
    NomeRegione VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS citta (
    CittaID INT PRIMARY KEY AUTO_INCREMENT,
    NomeCitta VARCHAR(50) NOT NULL,
    RegioneID INT,
    FOREIGN KEY (RegioneID) REFERENCES regioni(RegioneID)
);

CREATE TABLE IF NOT EXISTS reseller (
    ResellerID INT PRIMARY KEY AUTO_INCREMENT,
    NomeReseller VARCHAR(100) NOT NULL,
    CittaID INT,
    FOREIGN KEY (CittaID) REFERENCES citta(CittaID)
);

-- Tabelle per i Fatti (Vendite)
CREATE TABLE IF NOT EXISTS ordini_testata (
    DocumentoID INT PRIMARY KEY AUTO_INCREMENT,
    CodiceDocumento VARCHAR(20) NOT NULL,
    DataOrdine DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS ordini_dettaglio (
    DettaglioID INT PRIMARY KEY AUTO_INCREMENT,
    DocumentoID INT,
    RigaDocumento INT NOT NULL,
    ProdottoID INT,
    ResellerID INT,
    Quantita INT NOT NULL,
    PrezzoUnitario DECIMAL(10,2) NOT NULL,
    CostoUnitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (DocumentoID) REFERENCES ordini_testata(DocumentoID),
    FOREIGN KEY (ProdottoID) REFERENCES prodotti(ProdottoID),
    FOREIGN KEY (ResellerID) REFERENCES reseller(ResellerID)
);


-- ========================================================================
-- 2. POPOLAMENTO DATI DI TEST 
-- ========================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE ordini_dettaglio;
TRUNCATE TABLE ordini_testata;
TRUNCATE TABLE reseller;
TRUNCATE TABLE citta;
TRUNCATE TABLE regioni;
TRUNCATE TABLE prodotti;
TRUNCATE TABLE sottocategorie;
TRUNCATE TABLE categorie;
SET FOREIGN_KEY_CHECKS = 1;

-- Inserimento Categorie e Sottocategorie
INSERT INTO categorie (NomeCategoria) VALUES ('Elettronica'), ('Abbigliamento');
INSERT INTO sottocategorie (NomeSottocategoria, CategoriaID) VALUES ('Smartphone', 1), ('Computer', 1), ('Giacche', 2);
INSERT INTO prodotti (NomeProdotto, SottocategoriaID) VALUES ('iPhone 15', 1), ('MacBook Pro', 2), ('Giacca a vento', 3);

-- Inserimento Geografia e Reseller
INSERT INTO regioni (NomeRegione) VALUES ('Lombardia'), ('Lazio');
INSERT INTO citta (NomeCitta, RegioneID) VALUES ('Milano', 1), ('Roma', 2);
INSERT INTO reseller (NomeReseller, CittaID) VALUES ('TechStore Milano', 1), ('GlobalShop Roma', 2);

-- Inserimento Ordini (Testata e Dettaglio)
INSERT INTO ordini_testata (CodiceDocumento, DataOrdine) VALUES ('DOC-2026-001', '2026-05-10'), ('DOC-2026-002', '2026-05-12');
INSERT INTO ordini_dettaglio (DocumentoID, RigaDocumento, ProdottoID, ResellerID, Quantita, PrezzoUnitario, CostoUnitario) VALUES 
(1, 1, 1, 1, 10, 999.00, 600.00), -- iPhone a Milano (Profitto: 399*10)
(1, 2, 2, 1, 5, 1999.00, 1300.00), -- MacBook a Milano
(2, 1, 3, 2, 20, 120.00, 50.00);    -- Giacche a Roma


-- ========================================================================
-- 3. CREAZIONE DELLE VISTE RICHIESTE DALL'ESERCIZIO
-- ========================================================================

-- Es. 1: Vista Product (Anagrafica completa prodotto con chiavi logiche per Excel)
CREATE OR REPLACE VIEW Product AS
SELECT 
    p.ProdottoID,             -- Chiave primaria per la relazione logica in Power Pivot
    p.NomeProdotto,
    s.NomeSottocategoria,
    c.NomeCategoria
FROM prodotti p
JOIN sottocategorie s ON p.SottocategoriaID = s.SottocategoriaID
JOIN categorie c ON s.CategoriaID = c.CategoriaID;

-- Es. 2: Vista Reseller (Anagrafica completa reseller con chiavi logiche per Excel)
CREATE OR REPLACE VIEW Reseller AS
SELECT 
    r.ResellerID,             -- Chiave primaria per la relazione logica in Power Pivot
    r.NomeReseller,
    cit.NomeCitta,
    reg.NomeRegione
FROM reseller r
JOIN citta cit ON r.CittaID = cit.CittaID
JOIN regioni reg ON cit.RegioneID = reg.RegioneID;

-- Es. 3: Vista Sales (Fatti di vendita con metriche calcolate esplicitamente)
CREATE OR REPLACE VIEW Sales AS
SELECT 
    d.DataOrdine,
    d.CodiceDocumento,
    r.RigaDocumento,
    r.ProdottoID,             -- Chiave esterna verso la vista Product
    r.ResellerID,             -- Chiave esterna verso la vista Reseller
    r.Quantita,
    (r.PrezzoUnitario * r.Quantita) AS ImportoTotale,                       -- Calcolo Ricavo Totale
    ((r.PrezzoUnitario - r.CostoUnitario) * r.Quantita) AS Profitto          -- Calcolo Profitto Netto
FROM ordini_testata d
JOIN ordini_dettaglio r ON d.DocumentoID = r.DocumentoID;


-- ========================================================================
-- 4. VERIFICA FUNZIONAMENTO VISTE
-- ========================================================================
SELECT * FROM Product;
SELECT * FROM Reseller;
SELECT * FROM Sales;