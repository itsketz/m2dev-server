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
