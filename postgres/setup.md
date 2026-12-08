# Install Postgres: works for mac or linux

- Install PostgreSQL:
  - `sudo apt update`
  - `sudo apt install postgresql postgresql-contrib`
  - `sudo service postgresql start`
- To use postgres, we need a role and a database that matches the role's name:
  - `sudo -u postgres createuser --interactive`
    - If you get the error `could not change directory to "/home/user_name": Permission denied`, then you may need to run `sudo chmod og+rX /home /home/user_name`.
    - Enter your linux user name.
    - Enter `y` for "Shall the new role be a superuser?"
- Create a new database for the superuser:
  - `sudo -u postgres createdb "linux user name"`
- Create a password for the new pg user:
  - `sudo -u "linux user name" psql`
  - `\password`
  - Enter a password. **DO NOT** forget it.
  - `\q`
