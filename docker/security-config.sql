-- ============================================================================
-- OTServer Security Configuration
-- Configurações de segurança e auditoria para o banco de dados
-- ============================================================================

-- ============================================================================
-- 1. TABELA DE AUDITORIA DE CONTAS DE ADMIN
-- ============================================================================
-- Rastreia todas as alterações de contas administrativas

CREATE TABLE IF NOT EXISTS `account_audit_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `account_name` varchar(32) NOT NULL,
  `action` varchar(50) NOT NULL,
  `details` text,
  `performed_by` varchar(32),
  `performed_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `ip_address` varchar(45),
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`),
  KEY `performed_at` (`performed_at`),
  KEY `action` (`action`),
  CONSTRAINT `fk_audit_log_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. ESTENDER TABELA DE CONTAS COM CAMPOS DE SEGURANÇA
-- ============================================================================

-- Adiciona campos de rastreamento de segurança (se não existirem)
ALTER TABLE `accounts` 
ADD COLUMN `last_password_change` int(11) DEFAULT 0 AFTER `creation`,
ADD COLUMN `created_by_admin` varchar(32) DEFAULT NULL AFTER `last_password_change`,
ADD COLUMN `last_login_at` int(11) DEFAULT 0 AFTER `created_by_admin`,
ADD COLUMN `failed_logins` int(11) DEFAULT 0 AFTER `last_login_at`,
ADD COLUMN `locked_until` int(11) DEFAULT 0 AFTER `failed_logins`,
ADD COLUMN `password_changed_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER `locked_until`;

-- ============================================================================
-- 3. TABELA DE IP SUSPEITOS (PROTEÇÃO CONTRA BRUTE FORCE)
-- ============================================================================

CREATE TABLE IF NOT EXISTS `failed_login_attempts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `attempt_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `attempt_count` int(11) DEFAULT 1,
  `locked` tinyint(1) DEFAULT 0,
  `locked_until` timestamp NULL,
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`),
  KEY `ip_address` (`ip_address`),
  KEY `attempt_at` (`attempt_at`),
  CONSTRAINT `fk_failed_login_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. TABELA DE SESSÕES DE ADMIN
-- ============================================================================
-- Rastreia quem fez login e quando

CREATE TABLE IF NOT EXISTS `admin_sessions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `account_name` varchar(32) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `session_token` varchar(255),
  `logged_in_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `last_activity` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `logged_out_at` timestamp NULL,
  `active` tinyint(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`),
  KEY `session_token` (`session_token`),
  KEY `active` (`active`),
  CONSTRAINT `fk_admin_session_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. TABELA DE CONFIGURAÇÕES DE SEGURANÇA
-- ============================================================================

CREATE TABLE IF NOT EXISTS `security_config` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) NOT NULL UNIQUE,
  `setting_value` text,
  `description` text,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `setting_key` (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insere configurações padrão de segurança
INSERT IGNORE INTO `security_config` (`setting_key`, `setting_value`, `description`) VALUES
('min_password_length', '10', 'Comprimento mínimo de senha para admin'),
('max_failed_login_attempts', '5', 'Número máximo de tentativas de login falhadas'),
('lockout_duration_minutes', '30', 'Tempo de bloqueio após falhas de login (minutos)'),
('password_expiry_days', '0', 'Dias para expiração de senha (0 = nunca expira)'),
('require_2fa', 'false', 'Requer autenticação de dois fatores'),
('admin_audit_enabled', 'true', 'Registra alterações de contas admin'),
('ip_whitelist_enabled', 'false', 'Ativa whitelist de IPs para admin');

-- ============================================================================
-- 6. TRIGGERS PARA AUDITORIA AUTOMÁTICA
-- ============================================================================

-- Trigger para registrar criação de conta admin
DELIMITER $$

DROP TRIGGER IF EXISTS `account_insert_audit` $$
CREATE TRIGGER `account_insert_audit` AFTER INSERT ON `accounts`
FOR EACH ROW
BEGIN
  IF NEW.type = 5 THEN
    INSERT INTO `account_audit_log` (account_id, account_name, action, details, performed_at)
    VALUES (NEW.id, NEW.name, 'CREATE', 
            CONCAT('Email: ', NEW.email, ', Type: ', NEW.type), 
            NOW());
  END IF;
END$$

-- Trigger para registrar alteração de conta admin (password)
DROP TRIGGER IF EXISTS `account_update_audit` $$
CREATE TRIGGER `account_update_audit` AFTER UPDATE ON `accounts`
FOR EACH ROW
BEGIN
  IF NEW.type = 5 THEN
    IF OLD.password != NEW.password THEN
      INSERT INTO `account_audit_log` (account_id, account_name, action, details, performed_at)
      VALUES (NEW.id, NEW.name, 'PASSWORD_CHANGE', 'Senha alterada', NOW());
      
      UPDATE `accounts` SET last_password_change = UNIX_TIMESTAMP(NOW()) WHERE id = NEW.id;
    END IF;
    
    IF OLD.email != NEW.email THEN
      INSERT INTO `account_audit_log` (account_id, account_name, action, details, performed_at)
      VALUES (NEW.id, NEW.name, 'EMAIL_CHANGE', 
              CONCAT('De: ', OLD.email, ' Para: ', NEW.email), NOW());
    END IF;
  END IF;
END$$

-- Trigger para registrar deleção de conta admin
DROP TRIGGER IF EXISTS `account_delete_audit` $$
CREATE TRIGGER `account_delete_audit` BEFORE DELETE ON `accounts`
FOR EACH ROW
BEGIN
  IF OLD.type = 5 THEN
    INSERT INTO `account_audit_log` (account_id, account_name, action, details, performed_at)
    VALUES (OLD.id, OLD.name, 'DELETE', 'Conta removida', NOW());
  END IF;
END$$

DELIMITER ;

-- ============================================================================
-- 7. ÍNDICES PARA PERFORMANCE
-- ============================================================================

-- Adiciona índices úteis para auditoria e segurança
CREATE INDEX IF NOT EXISTS `idx_accounts_type_created` ON `accounts`(type, creation);
CREATE INDEX IF NOT EXISTS `idx_accounts_name_type` ON `accounts`(name, type);
CREATE INDEX IF NOT EXISTS `idx_audit_log_account_action` ON `account_audit_log`(account_id, action);

-- ============================================================================
-- 8. VIEWS ÚTEIS PARA MONITORAMENTO
-- ============================================================================

-- View de admins ativos com último acesso
CREATE OR REPLACE VIEW `v_active_admins` AS
SELECT 
  a.id,
  a.name,
  a.email,
  a.type,
  FROM_UNIXTIME(a.creation) as created_at,
  FROM_UNIXTIME(a.last_login_at) as last_login,
  CASE 
    WHEN a.locked_until > UNIX_TIMESTAMP(NOW()) THEN 'BLOQUEADO'
    ELSE 'ATIVO'
  END as status
FROM accounts a
WHERE a.type = 5
ORDER BY a.creation DESC;

-- View de log de auditoria recente
CREATE OR REPLACE VIEW `v_recent_admin_audit` AS
SELECT 
  al.account_name,
  al.action,
  al.details,
  al.performed_at,
  al.ip_address
FROM account_audit_log al
ORDER BY al.performed_at DESC
LIMIT 100;

-- ============================================================================
-- 9. PROCEDIMENTOS ARMAZENADOS ÚTEIS
-- ============================================================================

DELIMITER $$

-- Procedimento para limpar logs de auditoria antigos
DROP PROCEDURE IF EXISTS `cleanup_old_audit_logs` $$
CREATE PROCEDURE `cleanup_old_audit_logs`(IN days_to_keep INT)
BEGIN
  DELETE FROM `account_audit_log` 
  WHERE performed_at < DATE_SUB(NOW(), INTERVAL days_to_keep DAY);
END$$

-- Procedimento para limpar tentativas de login falhadas
DROP PROCEDURE IF EXISTS `cleanup_failed_login_attempts` $$
CREATE PROCEDURE `cleanup_failed_login_attempts`(IN days_to_keep INT)
BEGIN
  DELETE FROM `failed_login_attempts` 
  WHERE attempt_at < DATE_SUB(NOW(), INTERVAL days_to_keep DAY);
END$$

-- Procedimento para verificar e desbloquear IPs expirados
DROP PROCEDURE IF EXISTS `unlock_expired_lockouts` $$
CREATE PROCEDURE `unlock_expired_lockouts`()
BEGIN
  UPDATE `failed_login_attempts` 
  SET locked = 0 
  WHERE locked = 1 AND locked_until < NOW();
  
  UPDATE `accounts` 
  SET locked_until = 0 
  WHERE locked_until > 0 AND locked_until < UNIX_TIMESTAMP(NOW());
END$$

DELIMITER ;

-- ============================================================================
-- 10. INSTRUÇÕES DE USO
-- ============================================================================

/*
  COMANDOS ÚTEIS APÓS CONFIGURAR:
  
  1. Ver admins ativos:
     SELECT * FROM v_active_admins;
  
  2. Ver histórico de auditoria recente:
     SELECT * FROM v_recent_admin_audit;
  
  3. Limpar logs antigos (manter últimos 90 dias):
     CALL cleanup_old_audit_logs(90);
  
  4. Limpar tentativas de login falhadas:
     CALL cleanup_failed_login_attempts(30);
  
  5. Desbloquear IPs com lockout expirado:
     CALL unlock_expired_lockouts();
  
  6. Ver tentativas de login falhadas:
     SELECT * FROM failed_login_attempts WHERE locked = 1;
  
  7. Ver sessões ativas de admin:
     SELECT * FROM admin_sessions WHERE active = 1;

*/

-- ============================================================================
-- FIM - CONFIGURAÇÕES DE SEGURANÇA
-- ============================================================================
