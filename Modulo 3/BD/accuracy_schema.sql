CREATE DATABASE IF NOT EXISTS Accuracy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE Accuracy;

#1) USUÁRIOS E AUTENTICAÇÃO
CREATE TABLE Usuario (
  id_usuario         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome_usuario       VARCHAR(100) NOT NULL,
  cpf_usuario        CHAR(11) NOT NULL,
  telefone_usuario   VARCHAR(11) NOT NULL,    
  email_usuario      VARCHAR(120) NOT NULL,
  senha_usuario      VARCHAR(255) NULL,           
  perfil_usuario     ENUM('Conservador','Moderado','Agressivo') NULL DEFAULT NULL,
  foto_url_usuario   VARCHAR(255) NULL,
  email_verificado_usuario TINYINT(1) NOT NULL DEFAULT 0,
  ativo_usuario      TINYINT(1) NOT NULL DEFAULT 1,   
  criado_em          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_usuario_email (email_usuario),
  UNIQUE KEY uk_usuario_cpf (cpf_usuario)
) ENGINE=InnoDB;

CREATE TABLE Token_Usuario (
  id_token       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario     INT UNSIGNED NOT NULL,
  tipo_token     ENUM('verificacao_email','redefinicao_senha') NOT NULL,
  token_hash     VARCHAR(255) NOT NULL,
  expira_em      DATETIME NOT NULL,
  usado_em       DATETIME NULL,
  criado_em      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  KEY idx_token_hash (token_hash)
) ENGINE=InnoDB;

/*Sessões / refresh tokens. Mesmo usando JWT (sem estado), isso é
necessário para o botão "Encerrar sessão em todos os dispositivos"
da tela de Segurança — sem guardar nada, não existe o que revogar.*/
CREATE TABLE Sessao_Usuario (
  id_sessao           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario          INT UNSIGNED NOT NULL,
  refresh_token_hash  VARCHAR(255) NOT NULL,
  dispositivo_sessao  VARCHAR(150) NULL,       #user-agent / modelo do aparelho
  criado_em           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expira_em           DATETIME NOT NULL,
  revogado_em         DATETIME NULL,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

#Login social (Google / GitHub / LinkedIn, na tela de login)
CREATE TABLE Usuario_OAuth (
  id_oauth          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario        INT UNSIGNED NOT NULL,
  provedor_oauth    ENUM('Google','GitHub','LinkedIn') NOT NULL,
  id_externo_oauth  VARCHAR(190) NOT NULL,      ##ID do usuário no provedor
  email_oauth       VARCHAR(120) NULL,
  criado_em         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  UNIQUE KEY uk_oauth_provedor_externo (provedor_oauth, id_externo_oauth)
) ENGINE=InnoDB;

#Telas "Aparência" e "Notificações" do Perfil — 1 linha por usuário
CREATE TABLE Preferencia_Usuario (
  id_usuario                     INT UNSIGNED PRIMARY KEY,
  tema_preferencia               ENUM('Escuro','Claro','Automático') NOT NULL DEFAULT 'Escuro',
  notif_aporte_preferencia       TINYINT(1) NOT NULL DEFAULT 1,
  notif_preco_preferencia        TINYINT(1) NOT NULL DEFAULT 1,
  notif_noticias_preferencia     TINYINT(1) NOT NULL DEFAULT 1,
  notif_aprendizado_preferencia  TINYINT(1) NOT NULL DEFAULT 1,
  atualizado_em                  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

#2) ATIVOS E COTAÇÕES

/*Catálogo COMPARTILHADO de ativos — não pertence a nenhum usuário.
Todo mundo compartilha o mesmo registro de "PETR4" ou "Bitcoin".*/
CREATE TABLE Ativo (
  id_ativo                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  simbolo_ativo             VARCHAR(15) NOT NULL,   #PETR4, BTC, USD, CDB-NU-01...
  nome_ativo                VARCHAR(100) NOT NULL,  #Petrobras, Bitcoin, CDB Nubank...
  categoria_ativo           ENUM('Ações','Cripto','Renda Fixa','FIIs','Internacional') NOT NULL,
  cotacao_automatica_ativo  TINYINT(1) NOT NULL DEFAULT 1,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_ativo_simbolo (simbolo_ativo)
) ENGINE=InnoDB;

CREATE TABLE Cotacao_Ativo (
  id_cotacao                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_ativo                    INT UNSIGNED NOT NULL,
  data_cotacao                DATE NOT NULL,
  preco_fechamento_cotacao    DECIMAL(14,4) NOT NULL,
  criado_em                   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_ativo) REFERENCES Ativo(id_ativo),
  UNIQUE KEY uk_cotacao_ativo_data (id_ativo, data_cotacao)
) ENGINE=InnoDB;

#3) CARTEIRA E INVESTIMENTOS

CREATE TABLE Carteira (
  id_carteira           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario            INT UNSIGNED NOT NULL,
  nome_carteira         VARCHAR(60) NOT NULL DEFAULT 'Carteira principal',
  tipo_carteira         ENUM('Real','Simulada') NOT NULL DEFAULT 'Real',
  saldo_livre_carteira  DECIMAL(14,2) NOT NULL DEFAULT 0.00, #dinheiro disponível, não investido
  criado_em             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

/*Posição ATUAL (quanto o usuário tem de cada ativo agora). Não é
histórico — é recalculada/atualizada a cada novo Aporte.*/
CREATE TABLE Item_Investimento (
  id_item_investimento  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_carteira           INT UNSIGNED NOT NULL,
  id_ativo              INT UNSIGNED NOT NULL,
  quantidade_item       DECIMAL(18,8) NOT NULL DEFAULT 0, # 8 casas p/ cripto fracionado
  preco_medio_item      DECIMAL(14,4) NOT NULL DEFAULT 0, # preço médio pago (custo)
  atualizado_em         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_carteira) REFERENCES Carteira(id_carteira) ON DELETE CASCADE,
  FOREIGN KEY (id_ativo) REFERENCES Ativo(id_ativo),
  UNIQUE KEY uk_item_carteira_ativo (id_carteira, id_ativo)
) ENGINE=InnoDB;

#4) APORTES (TRANSAÇÕES)

#Cada linha = 1 transação real (compra, venda ou dividendo recebido).
CREATE TABLE Aporte (
  id_aporte          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_carteira        INT UNSIGNED NOT NULL,
  id_ativo           INT UNSIGNED NOT NULL,
  tipo_aporte        ENUM('Compra','Venda','Dividendo') NOT NULL DEFAULT 'Compra',
  quantidade_aporte  DECIMAL(18,8) NULL,        # pode ser NULL em Dividendo (só entra valor em R$)
  valor_aporte       DECIMAL(14,2) NOT NULL,
  recorrencia_aporte ENUM('Único','Diário','Semanal','Mensal','Anual') NOT NULL DEFAULT 'Único',
  status_aporte      ENUM('Pendente','Concluída','Cancelada') NOT NULL DEFAULT 'Concluída',
  observacao_aporte  VARCHAR(255) NULL,
  data_aporte        DATE NOT NULL,
  criado_em          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_carteira) REFERENCES Carteira(id_carteira) ON DELETE CASCADE,
  FOREIGN KEY (id_ativo) REFERENCES Ativo(id_ativo),
  KEY idx_aporte_carteira_data (id_carteira, data_aporte)
) ENGINE=InnoDB;

/* Regra de aporte recorrente (tela Aportes → lista "Recorrentes
ativos" com toggle ligado/desligado). Um job/cron lê esta tabela
e, quando a data bate, cria uma nova linha em Aporte.*/
CREATE TABLE Aporte_Recorrente (
  id_aporte_recorrente        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_carteira                 INT UNSIGNED NOT NULL,
  id_ativo                    INT UNSIGNED NOT NULL,
  valor_recorrente            DECIMAL(14,2) NOT NULL,
  frequencia_recorrente       ENUM('Diário','Semanal','Mensal','Anual') NOT NULL,
  dia_referencia_recorrente   TINYINT UNSIGNED NULL,  -- dia do mês/semana de referência
  ativo_flag_recorrente       TINYINT(1) NOT NULL DEFAULT 1, -- toggle ligado/desligado
  proxima_execucao_recorrente DATE NULL,
  criado_em                   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_carteira) REFERENCES Carteira(id_carteira) ON DELETE CASCADE,
  FOREIGN KEY (id_ativo) REFERENCES Ativo(id_ativo)
) ENGINE=InnoDB;

#5) NOTIFICAÇÕES

CREATE TABLE Notificacao (
  id_notificacao        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario            INT UNSIGNED NOT NULL,
  titulo_notificacao    VARCHAR(120) NOT NULL,
  mensagem_notificacao  VARCHAR(255) NOT NULL,
  tipo_notificacao      ENUM('Aporte','Preço','Notícia','Sistema','Aprendizado') NOT NULL DEFAULT 'Sistema',
  lida_notificacao      TINYINT(1) NOT NULL DEFAULT 0,
  criado_em             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  KEY idx_notificacao_usuario_lida (id_usuario, lida_notificacao)
) ENGINE=InnoDB;

#6) APRENDIZADO (aba "Aprendizado" do app)

CREATE TABLE Curso (
  id_curso               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  titulo_curso           VARCHAR(150) NOT NULL,
  descricao_curso        TEXT NULL,
  categoria_curso        ENUM('Iniciante','Renda Fixa','FIIs','Ações','Cripto') NOT NULL,
  nivel_curso            ENUM('Iniciante','Intermediário','Avançado') NOT NULL,
  duracao_minutos_curso  SMALLINT UNSIGNED NOT NULL,
  url_video_curso        VARCHAR(255) NOT NULL,
  url_thumb_curso        VARCHAR(255) NULL,
  id_administrador       INT UNSIGNED NULL,  #quem cadastrou o conteúdo (FK abaixo, seção 7)
  criado_em              TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Trilha (
  id_trilha    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  titulo_trilha VARCHAR(120) NOT NULL,  -- ex: "Começando a investir"
  icone_trilha VARCHAR(50) NULL,
  ordem_trilha SMALLINT UNSIGNED NULL,
  criado_em    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

/* Um "passo" de uma trilha, apontando pra um curso (vídeo/aula).
É o ATIVIDADE do rascunho do professor, ligando FORMAÇÃO a CURSO.*/
CREATE TABLE Atividade (
  id_atividade     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_trilha        INT UNSIGNED NOT NULL,
  id_curso         INT UNSIGNED NOT NULL,
  ordem_atividade  SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  FOREIGN KEY (id_trilha) REFERENCES Trilha(id_trilha) ON DELETE CASCADE,
  FOREIGN KEY (id_curso) REFERENCES Curso(id_curso),
  UNIQUE KEY uk_atividade_trilha_curso (id_trilha, id_curso)
) ENGINE=InnoDB;

/*Progresso do usuário em cada atividade (ITEM_PROGRESS do rascunho).
É daqui que vem o "5/8 aulas" e a barra de 75% da tela Aprendizado.*/
CREATE TABLE Item_Progresso (
  id_item_progresso        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario               INT UNSIGNED NOT NULL,
  id_atividade             INT UNSIGNED NOT NULL,
  percentual_progresso     TINYINT UNSIGNED NOT NULL DEFAULT 0,
  concluido_progresso      TINYINT(1) NOT NULL DEFAULT 0,
  ultima_posicao_segundos  INT UNSIGNED NULL,  -- retomar o vídeo de onde parou
  atualizado_em            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_atividade) REFERENCES Atividade(id_atividade) ON DELETE CASCADE,
  UNIQUE KEY uk_progresso_usuario_atividade (id_usuario, id_atividade)
) ENGINE=InnoDB;

#Ícone de "salvar" nos cards de vídeo da tela Aprendizado
CREATE TABLE Favorito_Curso (
  id_usuario  INT UNSIGNED NOT NULL,
  id_curso    INT UNSIGNED NOT NULL,
  criado_em   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario, id_curso),
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_curso) REFERENCES Curso(id_curso) ON DELETE CASCADE
) ENGINE=InnoDB;

#7) ADMINISTRAÇÃO E NOTÍCIAS

/*Tabela separada de Usuario (não é só um "papel"/role) porque foi
assim que o rascunho do professor desenhou: ADM como entidade própria.*/
CREATE TABLE Administrador (
  id_administrador            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome_administrador          VARCHAR(100) NOT NULL,
  email_administrador         VARCHAR(120) NOT NULL,
  senha_administrador         VARCHAR(255) NOT NULL,
  nivel_acesso_administrador  ENUM('Editor','Master') NOT NULL DEFAULT 'Editor',
  criado_em                   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_admin_email (email_administrador)
) ENGINE=InnoDB;

ALTER TABLE Curso
  ADD CONSTRAINT fk_curso_administrador
  FOREIGN KEY (id_administrador) REFERENCES Administrador(id_administrador);

#Notícias/avisos publicados pelo ADM (ADM 1—N Notícias no rascunho)
CREATE TABLE Noticia (
  id_noticia         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_administrador   INT UNSIGNED NOT NULL,
  titulo_noticia     VARCHAR(150) NOT NULL,
  resumo_noticia     VARCHAR(255) NULL,
  conteudo_noticia   TEXT NOT NULL,
  categoria_noticia  ENUM('Mercado','Produto','Educacional') NOT NULL DEFAULT 'Mercado',
  publicada_em       DATETIME NULL,
  criado_em          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_administrador) REFERENCES Administrador(id_administrador)
) ENGINE=InnoDB;

#8) QUESTIONÁRIO DE PERFIL DE INVESTIDOR

/*ATENÇÃO: esta seção é a minha INTERPRETAÇÃO das entidades "Campo"
-- e "Ocorrência" do rascunho do professor — a caligrafia não deixou
-- 100% claro o que ele quis dizer ali. O que montei abaixo é o
-- clássico questionário de "qual é o seu perfil de investidor?"
-- (Campo = pergunta, Ocorrência = alternativa de resposta com peso),
-- porque é o que mais faz sentido ligado a Perfil/Usuário. Se o
-- professor quis dizer outra coisa, me diga o que era que eu ajusto
-- só este bloco — ele é independente do resto do banco.
*/

CREATE TABLE Campo (
  id_campo         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  descricao_campo  VARCHAR(255) NOT NULL,   #ex: "Qual seu objetivo ao investir?"
  ordem_campo      SMALLINT UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE Ocorrencia (
  id_ocorrencia         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_campo              INT UNSIGNED NOT NULL,
  descricao_ocorrencia  VARCHAR(255) NOT NULL, #ex: "Preservar capital, mesmo rendendo pouco"
  pontuacao_ocorrencia  TINYINT UNSIGNED NOT NULL, #peso: a soma decide Conservador/Moderado/Agressivo
  FOREIGN KEY (id_campo) REFERENCES Campo(id_campo) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Usuario_Resposta_Perfil (
  id_resposta    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario     INT UNSIGNED NOT NULL,
  id_campo       INT UNSIGNED NOT NULL,
  id_ocorrencia  INT UNSIGNED NOT NULL,
  respondido_em  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_campo) REFERENCES Campo(id_campo),
  FOREIGN KEY (id_ocorrencia) REFERENCES Ocorrencia(id_ocorrencia)
) ENGINE=InnoDB;

#9) VIEWS AUXILIARES (deixam as queries do Dashboard bem mais simples)

/*Resumo por carteira: total investido (custo), valor de mercado
atual (pela cotação mais recente de cada ativo) e rendimento.
É daqui que saem os 3 cards do topo do Dashboard/Carteira.*/
CREATE VIEW vw_carteira_resumo AS
SELECT
  c.id_carteira,
  c.id_usuario,
  c.saldo_livre_carteira,
  COALESCE(SUM(ii.quantidade_item * ii.preco_medio_item), 0) AS total_investido,
  COALESCE(SUM(ii.quantidade_item * cot.preco_fechamento_cotacao), 0) AS valor_mercado_atual,
  COALESCE(SUM(ii.quantidade_item * cot.preco_fechamento_cotacao), 0)
    - COALESCE(SUM(ii.quantidade_item * ii.preco_medio_item), 0) AS rendimento
FROM Carteira c
LEFT JOIN Item_Investimento ii ON ii.id_carteira = c.id_carteira
LEFT JOIN Ativo a ON a.id_ativo = ii.id_ativo
LEFT JOIN Cotacao_Ativo cot ON cot.id_ativo = a.id_ativo
  AND cot.data_cotacao = (
    SELECT MAX(c2.data_cotacao) FROM Cotacao_Ativo c2 WHERE c2.id_ativo = a.id_ativo
  )
GROUP BY c.id_carteira, c.id_usuario, c.saldo_livre_carteira;

#Distribuição por categoria — alimenta o gráfico donut
CREATE VIEW vw_distribuicao_carteira AS
SELECT
  ii.id_carteira,
  a.categoria_ativo,
  SUM(ii.quantidade_item * cot.preco_fechamento_cotacao) AS valor_categoria
FROM Item_Investimento ii
JOIN Ativo a ON a.id_ativo = ii.id_ativo
JOIN Cotacao_Ativo cot ON cot.id_ativo = a.id_ativo
  AND cot.data_cotacao = (
    SELECT MAX(c2.data_cotacao) FROM Cotacao_Ativo c2 WHERE c2.id_ativo = a.id_ativo
  )
GROUP BY ii.id_carteira, a.categoria_ativo;

#10) FUTURO (opcional) — Assistente de IA

CREATE TABLE Conversa_Assistente (
id_conversa      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
id_usuario       INT UNSIGNED NOT NULL,
titulo_conversa  VARCHAR(120) NULL,
criado_em        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Mensagem_Assistente (
id_mensagem         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
id_conversa         INT UNSIGNED NOT NULL,
remetente_mensagem  ENUM('Usuario','Assistente') NOT NULL,
conteudo_mensagem   TEXT NOT NULL,
criado_em           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (id_conversa) REFERENCES Conversa_Assistente(id_conversa) ON DELETE CASCADE
) ENGINE=InnoDB;
