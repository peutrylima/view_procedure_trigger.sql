# Sistema de Gerenciamento de Biblioteca 📚

Este repositório contém um projeto de banco de dados SQL desenvolvido para gerenciar o fluxo de uma biblioteca, abrangendo desde o cadastro de leitores e livros até o controle de empréstimos e auditoria de dados.

O objetivo principal desta atividade foi praticar a implementação de **Views**, **Stored Procedures** e **Triggers** no SQL Server.

## 🛠️ Tecnologias Utilizadas
* **Banco de Dados:** SQL Server
* **Linguagem:** T-SQL

## 🏗️ Estrutura do Banco de Dados
O banco `BibliotecaDB` é composto pelas seguintes tabelas principais:
* `Leitor`: Armazena dados cadastrais dos usuários.
* `Livro`: Catálogo de obras com controle de estoque.
* `Emprestimo` / `EmprestimoItem`: Registro da movimentação de retirada de livros.
* `Auditoria`: Tabelas específicas para rastrear mudanças de estoque e títulos.

---

## 🚀 Funcionalidades Implementadas

### 1. Visualizações (Views)
As Views foram criadas para simplificar o acesso aos dados, ocultando a complexidade dos `JOINs`:
* `vw_LivrosDisponiveis`: Lista apenas livros ativos e com estoque positivo.
* `vw_EmprestimosComLeitor`: Relaciona empréstimos aos nomes dos leitores.
* `vw_ItensEmprestimoDetalhes`: Exibe os detalhes de cada item emprestado com o título do livro.

### 2. Automação com Stored Procedures
As Procedures encapsulam a lógica de escrita no banco, garantindo que as operações sigam as regras estabelecidas:
* `sp_AbrirEmprestimo`: Inicia um novo registro de empréstimo e retorna o ID gerado.
* `sp_AdicionarItemEmprestimo`: Adiciona livros ao empréstimo e calcula automaticamente a data prevista de devolução com base nos dias informados.

### 3. Integridade com Triggers
Os gatilhos (Triggers) garantem que certas ações ocorram automaticamente após eventos de inserção ou atualização:
* **Normalização:** O trigger `trg_InserirLeitor_EmailMinusculo` garante que todos os e-mails sejam salvos em letras minúsculas.
* **Auditoria:** O trigger `trg_AtualizarTituloLivro_Auditar` registra o histórico sempre que o título de um livro é alterado, guardando o valor antigo e o novo para conferência.
