# 0. Who Dis?

This exercise prints the effective username locally and on the target machine, then transfers a flag file with `scp`.

## Local script

`0-its_me.sh` prints the account running it using `whoami`:

```bash
chmod +x 0-its_me.sh
./0-its_me.sh
```

The local terminal transcript printed `kali`.

## Transfer and remote execution

The transcript shows the script copied to `student@10.42.85.214` and executed from `/home/student/`:

```bash
scp 0-its_me.sh student@10.42.85.214:/home/student/
ssh student@10.42.85.214
./0-its_me.sh
```

The remote script printed `student`. The flag recorded from the terminal transcript is in [`0-flag.txt`](0-flag.txt).

The transcript does not show the final `scp student@10.42.85.214:/home/student/0-flag.txt .` command, so the download itself is not claimed as verified.
