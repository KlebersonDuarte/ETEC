create database if not exists Accuracy;
use Accuracy;

create table if not exists Usuario (
id_usuario int unsigned auto_increment,
nome_usuario varchar(20) not null,
sobrenome_usuario varchar(60) not null,
email_usuario varchar(90) not null,
numero_usuario char(11) not null,
senha_usuario varchar(120) not null,
perfil_usuario enum ('Conservador','Moderado','Agressivo') default ('Indefinido'),
foto_usuario blob,
primary key(id_usuario)
)engine =InnoDB;

/*create table if not exists Carteira(
id_carteira int unsigned auto_increment,

)engine = InnoDB;*/





create table if not exists Aportes(
id_aportes int unsigned auto_increment,
nome_aportes varchar(60) not null,
valor_aportes numeric(5,2) not null,
tipo_aportes enum('Compra','Venda') default ('Compra') not null,
recorrencia_aportes enum('Diário','Semanal','Mensal','Anual') default ('Indefinido') not null,
observacao_aportes text,
simbolos_aportes varchar (30) not null,

);