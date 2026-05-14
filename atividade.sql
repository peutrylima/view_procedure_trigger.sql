-- crie um banco de dados
CREATE DATABASE BibliotecaDB;
GO
USE BibliotecaDB;
GO

CREATE TABLE Leitor (
	LeitorID INT IDENTITY PRIMARY KEY,
	Nome VARCHAR(100) NOT NULL,
	Email VARCHAR(120) NULL,
	DataCadastro DATE NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Livro (
	LivroID INT IDENTITY PRIMARY KEY,
	Titulo VARCHAR(150) NOT NULL,
	Autor VARCHAR(120) NOT NULL,
	Categoria VARCHAR(80) NULL,
	Estoque INT NOT NULL DEFAULT 0,
	Ativo BIT NOT NULL DEFAULT 1
);

CREATE TABLE Emprestimo (
	EmprestimoID INT IDENTITY PRIMARY KEY,
	LeitorID INT NOT NULL,
	DataEmprestimo DATETIME NOT NULL DEFAULT GETDATE(),
	CONSTRAINT FK_Emprestimo_Leitor FOREIGN KEY (LeitorID)
	REFERENCES Leitor(LeitorID)
);

CREATE TABLE EmprestimoItem (
	EmprestimoItemID INT IDENTITY PRIMARY KEY,
	EmprestimoID INT NOT NULL,
	LivroID INT NOT NULL,
	Quantidade INT NOT NULL,
	DataPrevista DATE NOT NULL,
	DevolvidoEm DATE NULL,
	CONSTRAINT FK_EmprestimoItem_Emprestimo FOREIGN KEY
	(EmprestimoID) REFERENCES Emprestimo(EmprestimoID),
	CONSTRAINT FK_EmprestimoItem_Livro FOREIGN KEY (LivroID)
	REFERENCES Livro(LivroID)
);

-- Tabelas simples de auditoria

CREATE TABLE AuditoriaEstoqueLivro (
	AuditID INT IDENTITY PRIMARY KEY,
	LivroID INT NOT NULL,
	EstoqueAntigo INT NOT NULL,
	EstoqueNovo INT NOT NULL,
	Motivo VARCHAR(30) NOT NULL, -- 'EMPRESTIMO' ou 'DEVOLUCAO' ou 'AJUSTE'
	DataHora DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE AuditoriaTituloLivro (
	AuditID INT IDENTITY PRIMARY KEY,
	LivroID INT NOT NULL,
	TituloAntigo VARCHAR(150) NOT NULL,
	TituloNovo VARCHAR(150) NOT NULL,
	DataHora DATETIME NOT NULL DEFAULT GETDATE()
);

--1 QUESTÕES DE VIEWS

CREATE VIEW vw_LivrosDisponiveis
AS
	SELECT LivroID, Titulo, Autor, Categoria, Estoque 
	FROM Livro
	WHERE Ativo = 1 AND Estoque > 0;

CREATE VIEW vw_EmprestimosComLeitor
AS
	SELECT EmprestimoID, DataEmprestimo, Emprestimo.LeitorID, Nome AS NomeDoLeitor
	FROM Emprestimo
	JOIN Leitor ON Emprestimo.LeitorID = Leitor.LeitorID

CREATE VIEW vw_ItensEmprestimoDetalhes
AS
	SELECT EmprestimoID, EmprestimoItem.LivroID, Titulo, Quantidade, DataPrevista, DevolvidoEm
	FROM EmprestimoItem
	JOIN Livro ON EmprestimoItem.LivroID = Livro.LivroID

--2 QUESTÕES DE STORED PROCEDURES

CREATE PROCEDURE sp_AbrirEmprestimo
	@LeitorID INT
AS
	INSERT INTO Emprestimo (LeitorID)
	VALUES (@LeitorID);

	SELECT SCOPE_IDENTITY() AS EmprestimoID;

CREATE PROCEDURE sp_AdicionarItemEmprestimo
    @EmprestimoID INT,
    @LivroID INT,
    @Quantidade INT,
    @DiasParaDevolver INT
AS
BEGIN
    INSERT INTO EmprestimoItem (EmprestimoID, LivroID, Quantidade, DataPrevista)
    VALUES (@EmprestimoID, @LivroID, @Quantidade, DATEADD(DAY, @DiasParaDevolver, GETDATE()));

--3 QUESTÕES DE TRIGGERS

CREATE TRIGGER trg_InserirLeitor_EmailMinusculo
ON Leitor
FOR INSERT
AS
BEGIN
    UPDATE Leitor
    SET Leitor.Email = LOWER(i.Email)
    FROM Leitor
    JOIN inserted i ON Leitor.LeitorID = i.LeitorID
    WHERE i.Email IS NOT NULL;
END;

CREATE TRIGGER trg_AtualizarTituloLivro_Auditar
ON Livro
FOR UPDATE
AS
BEGIN
    IF UPDATE(Titulo)
    BEGIN
        INSERT INTO AuditoriaTituloLivro (LivroID, TituloAntigo, TituloNovo, DataHora)
        SELECT i.LivroID, d.Titulo, i.Titulo, GETDATE()
        FROM inserted i
        JOIN deleted d ON i.LivroID = d.LivroID
        WHERE i.Titulo <> d.Titulo; 
    END
END;