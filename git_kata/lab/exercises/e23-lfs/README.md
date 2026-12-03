# Git LFS: large files outside the repository

**Scenario:** a game project keeps big binary assets in git. Every
version of every video is stored forever, and every clone downloads all
of them. **Git LFS** (Large File Storage) keeps only a small pointer in
git and stores the real files separately, downloading just the versions
you check out. Move the project to LFS, including its history.

Practice repository: `~/practice/e23/assets/` (remote `origin` =
`~/practice/e23/server.git`, nothing pushed yet)
Answers: `~/answers/e23/qN`

---

## Tasks

1. Set up Git LFS for your user (once per machine).
2. `video.bin` (1.5 MB) was committed directly in `Add intro video`.
   Rewrite the history so that it is an LFS file in **every** commit.
   (Nothing is pushed yet, so rewriting is fine.)
3. Make git store all `*.psd` files with LFS, and commit that setting as
   `Track design files with LFS`.
4. Copy `~/practice/e23/incoming/design.psd` into the repository and
   commit it as `Add design`.
5. Save the list of files that LFS manages in `q5`.
6. Push `main` to `origin`, with the LFS files.
7. Clone `server.git` into `~/practice/e23/clone2` and check that the
   real files arrive, not pointers.
8. What does git itself store in its objects for an LFS file? One word
   into `q8`.

Check your work with `kata check e23`.
