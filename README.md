# Vegapay Monorepo for Frontend 🚀

## Initial Setup

- Install Node (Preferably nvm)
**Required Node version: v20+**

- Install pnpm (If not already installed)
 [Link here](https://pnpm.io/installation)

- Install dependencies

```shell
pnpm install
```

### Run App

```shell
pnpm run dev
```

### Add App

Example

```shell
pnpx nx g @nx/react:application forex-hq --directory=apps/mcc/forex-hq --pascalCaseFiles
```

#### Recommended VS Code extensions

1. nrwl.angular-console
2. streetsidesoftware.code-spell-checker
3. usernamehw.errorlens
4. aaron-bond.better-comments

## Running tasks

To execute tasks with Nx use the following syntax:

```shell
nx <target> <project> <...options>
```

You can also run multiple targets:

```shell
nx run-many -t <target1> <target2>
```

..or add `-p` to filter specific projects

```shell
nx run-many -t <target1> <target2> -p <proj1> <proj2>
```

---

## FAQs

- Unable to commit getting this error, *"Daemon process terminated and closed the connection"*
This issue should be fixed by resetting the nx cache. For that, run

```shell
pnpm run reset
```
