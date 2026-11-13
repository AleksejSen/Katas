# Permissions and ownership: fix a messy web server

**Scenario:** A web app was deployed to `/srv/app` by someone in a hurry.
Everything is owned by root, some files are world-writable, and the team
can't share files. Security flagged the server. Fix it.

Users `dev1` and `dev2` exist and are both in the group `webteam`.
The web server runs as the user `www-data`.

### Tasks

1. **Shared team folder.** `/srv/shared` must be:
   - owned by user `root` and group `webteam`
   - read/write/enter for owner and group, **no access at all for others**
   - new files created inside it must automatically get group `webteam`
     (hint: a special bit on the directory)

2. **Uploads.** Everything under `/srv/app/uploads` (the directory and all
   files inside, recursively) must be owned by `www-data:www-data`.

3. **Secrets.** `/srv/app/config/secrets.env` must be readable and writable
   **only by its owner** (root). Nobody else gets anything.

4. **Scripts.** `/srv/app/bin/deploy.sh` must be executable. Owner gets
   read/write/execute, group gets read/execute, others get nothing.

5. **World-writable files.** Some files under `/srv/app` are writable by
   *everyone*. Find them and remove **only** the write permission for others.
   Don't change anything else about them.
   Write the number of files you fixed to `~/answers/02-world-writable.txt`.

6. **Temp directory.** `/srv/app/tmp` must be writable by everyone (mode
   `777`), but users must not be able to delete each other's files
   (hint: like `/tmp`).

Check with:

```bash
kata check 02
```
