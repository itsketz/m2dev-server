1.: my.cnf sql_mode & bind-address:

It is highly recommended to modify sql_mode to sql_mode=NO_ENGINE_SUBSTITUTION in your
/usr/local/etc/mysql/my.cnf (MariaDB, FreeBSD) or /usr/local/my.cnf (MySQL5.6) or you will have DATA TRUNCATED errors.
Background: the default sql_mode of MariaDB contains STRICT_TRANS_TABLES. Up to refactoring step F-12a
(tested in step 3d with MariaDB 12.3.4) the db process then lost the item_proto/mob_proto mirror (about
1,340 rows rejected) and every login log (log.loginlog2). Both causes are fixed (22.12.2026): with
STRICT_TRANS_TABLES all server tests now run without SQL errors. NO_ENGINE_SUBSTITUTION is still
recommended for live servers, because not every code path is tested and in strict mode a query with an
unexpected value is lost completely instead of being truncated (decision of the project owner pending).
Existing databases: run sql/migration/f12a_proto_namen_64.sql once (longer name columns in mob_proto/
item_proto, see the script header). New installations already have them in player.sql.
Existing databases: also run sql/migration/2b16_highscore.sql once (creates the missing table player.highscore
for highscore.register/show and the fishing event board, safe to run while the server is up).
Target MariaDB version (project decision 15.12.2026): 12.3 LTS (tested: 12.3.4; also works with 11.8 LTS and 10.11).
MariaDB 10.6 is end-of-life since July 2026. Upgrading an existing database: stop db/game, backup,
install the new MariaDB, start it and run mariadb-upgrade once (tested 10.11 -> 12.3.4: all tables OK).
The example my.cnf binds MariaDB to 127.0.0.1 (step 2d, [2d-05]): the server files connect locally.
Only if you need connections from outside, use "bind-address = *" and restrict port 3306 with a firewall.
If you don't have the my.cnf file, just create it, here's the content what you should put:
MariaDB 10.6: https://pastebin.com/ps9ZyX4U
MySQL 5.6: https://pastebin.com/xNsP6pVA
(These example files also provided in this zip.)

2.: Create a user for the serverfile:

You have to create a metin2@localhost MySQL user with every Server Priviliges in order to make the serverfile work.
For password use the word "password" or you can change the password in CONFIG files and use your own password.

a.) You can create this user in navicat -> user -> new user
Fill the username (metin2), the host (localhost), and the password (password) then on Server Priviliges tab tick everything and click Save.

b.) Or you can create it in the FreeBSD console:
mysql -u root -p
(It will ask for your local root password, if it's empty then just press enter)
CREATE USER 'metin2'@'localhost' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON *.* TO 'metin2'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;

If you want a remote user (like root@% or somebody@%), you can create it the same way:
mysql -u root -p
CREATE USER 'root'@'%' IDENTIFIED BY '123456789';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;

SECURITY NOTES (step 2d, [2d-05] - please read before going live):
- The user/password examples above are examples only. Use your own long random passwords and put
  them into share/conf/game.txt and share/conf/db.txt (*_SQL lines).
- "ALL PRIVILEGES ON *.* ... WITH GRANT OPTION" is more than the server files need. Tested minimum
  (step 3d, login/warp/GM commands/hardening tests OK) - replace <password> with your own:
    CREATE USER 'metin2'@'localhost' IDENTIFIED BY '<password>';
    GRANT SELECT, INSERT, UPDATE, DELETE ON account.* TO 'metin2'@'localhost';
    GRANT SELECT, INSERT, UPDATE, DELETE ON common.* TO 'metin2'@'localhost';
    GRANT SELECT, INSERT, UPDATE, DELETE ON log.* TO 'metin2'@'localhost';
    GRANT SELECT, INSERT, UPDATE, DELETE ON player.* TO 'metin2'@'localhost';
    GRANT SELECT ON hotbackup.* TO 'metin2'@'localhost';
  The db process connects to hotbackup at start and waits forever if it has no right there.
  Migration scripts (sql/migration) need a separate admin user.
- Do not create root@'%' or other remote users unless you really need them.
- Admin text interface of the game cores (share/conf/game.txt): it is only active if both
  ADMINPAGE_PASSWORD and ADMINPAGE_IP are set. Use a long random password and only trusted
  (ideally local) addresses; the line is sent unencrypted over the game port.
- Several machines: game cores on other hosts must be listed in P2P_ALLOW_IP (game.txt or CONFIG),
  otherwise their P2P connections are refused.

3.: How to import the databases:

a.) You can import them in the FreeBSD console: (preferred way)
mysql -u root -p
(It will ask for your local root password, if it's empty then just press enter)
CREATE DATABASE account;
CREATE DATABASE common;
CREATE DATABASE player;
CREATE DATABASE log;
CREATE DATABASE hotbackup;
exit
(Yes, don't forget hotbackup, it's needed even if empty..)

Then import upload the .sqls to the server and import them:
mysql -u root -p account < /path/to/sql/account.sql
mysql -u root -p common < /path/to/sql/common.sql
mysql -u root -p player < /path/to/sql/player.sql
mysql -u root -p log < /path/to/sql/log.sql
(It will ask for your local root password, if it's empty then just press enter)

b.) Or use navicat: right click to the connection -> new database, once you created then right click to it -> execute sql file and select the .sql file.

4.: Accounts and passwords (step F-05a, 25.12.2026):

Account passwords are stored as Argon2id hashes ("$argon2id$v=19$m=65536,t=2,p=1$...", libsodium,
same format as PHP password_hash(..., PASSWORD_ARGON2ID)). The auth server checks them itself;
MySQL/MariaDB PASSWORD() is no longer used by the server files (it does not exist in MySQL 8).
- Existing databases: run sql/migration/f05a_account_password_argon2id.sql once (backup first, see
  the script header). It widens account.password to varchar(255). Old hashes created with
  PASSWORD() keep working and are converted to Argon2id at the next successful login.
- New accounts: do NOT use PASSWORD('...') any more. Create the hash with the tool "pwhash" (built
  with the server, next to game/db in the bin folder). It asks for the password twice without echo
  and never takes it as a command line argument:
    ./pwhash --sql <login> > new_account.sql     (login: a-z and 0-9, 2 to 30 characters)
    mariadb -u <admin-user> -p account < new_account.sql
    rm new_account.sql
  --delete-code <7 to 13 digits> sets the code for deleting a character (the last 7 digits),
  otherwise a random 7-digit code is printed on the screen. Since [G-11] part 3 only a hash of the
  code is stored (column delete_code_hash, social_id stays empty); pwhash needs the key
  DELETE_CODE_PEPPER for it: --pepper-file share/conf/db.txt (or environment DELETE_CODE_PEPPER).
  New delete code for an existing account: ./pwhash --reset-delete-code <login> --pepper-file
  share/conf/db.txt (prints the code once on the screen and an UPDATE line). Check that db, auth,
  website and pwhash use the same key: ./pwhash --key-id --pepper-file share/conf/db.txt must print
  the "key id" from the db and auth syslog. Details: Documents/db.md section 4b.
  New password for an existing account: ./pwhash --update <login> (prints an UPDATE line).
  Passwords: 1 to 16 characters (the client sends at most 16), ASCII recommended.
- The account "admin" in account.sql still has an old PASSWORD() hash (converted at its first login);
  set your own password for it with pwhash --update before going live.
- Details (parameters, configuration AUTH_PASSWORD_* in share/conf/game.txt): Documents/db.md section 4.

Existing databases: run sql/migration/g16_player_deleted.sql once (archive table player.player_deleted;
without it no character can be deleted).

5.: Registration in the client and e-mail confirmation (step F-05b, 26.12.2026):

Players can create an account in the login window of the client (button "Register"). The auth
server checks the input, hashes the password (Argon2id) and creates the account with
status 'UNCONF' (e-mail not confirmed yet); the login answers "UNCONF" until the address is
confirmed. Existing accounts are not affected (they keep status 'OK').
- Existing databases: run sql/migration/f05b_account_registration.sql once (backup first, see the
  script header; requires f05a). It makes account.email unique (NULL = no address; empty values
  become NULL, duplicates keep the address only on the lowest id, every changed value is saved in
  account.account_email_f05b_backup) and creates account_mail_queue and account_verification.
- The confirmation mail is sent by the mailer of the website (step W-01). Until it exists,
  confirm an account by hand:
    ./pwhash --confirm <login> | mariadb -u <admin-user> -p account
  or directly in SQL (same effect):
    UPDATE account.account SET status='OK' WHERE login='<login>' AND status='UNCONF';
    UPDATE account.account_mail_queue q JOIN account.account a ON a.id=q.account_id
       SET q.status='cancelled' WHERE a.login='<login>' AND q.type='verify'
       AND q.status IN ('pending','sending');
  Or switch the confirmation off for now: REGISTER_EMAIL_CONFIRM: 0 in share/conf/game.txt
  (new accounts start with 'OK', 'UNCONF' accounts may log in).
- Unconfirmed accounts (only counts): SELECT COUNT(*) FROM account.account WHERE status='UNCONF';
- Rules, rate limits (REGISTER_* in share/conf/game.txt) and the contract with the website:
  Documents/db.md section 4a, Documents/STRUKTUR.md chapter 4.15.

6.: Inventory with 4 pages (step F-16, 27.12.2026) - REQUIRED for existing databases:

The inventory has 4 pages (180 cells instead of 90). Equipped items are stored with their wear index
and do not move; the belt inventory moves from cells 152..167 to 224..239.
- Existing databases: stop db/game (old programs), backup, then run
  sql/migration/f16_inventory_4pages.sql once BEFORE starting the new db/game. It moves belt items and
  quickslot entries on belt cells and creates the table player.schema_migration with the entry
  'f16_inventory_4pages'. The new db refuses to start without this entry (syserr: "[F-16] ...").
  New installations: player.sql already contains the table and the entry.
- Server (db + game) and client (Metin2.exe + packs) must be updated together.

7.: Updating an existing database - overview and start check (step R2-07, 29.12.2026):

- All migrations in order, with dependencies and whether the server must be stopped:
  sql/migration/README.md (German).
- db (database player) and auth (database account) refuse to start until every mandatory migration is
  registered in <database>.schema_migration (syserr: "[R2-07] ..." lists the missing ones).
- Existing databases, once, before starting the new programs: stop the server, back up, then
    mariadb -u <admin-user> -p < register_existing.sql
  (in sql/migration; registers what is already applied), run every script it reports as missing
  ("FEHLT") and check again. New installations from sql/*.sql need none of this.
