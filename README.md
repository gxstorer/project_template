# Project Template

A blank research project with the folders, do-files, and paper already set up. Stata saves every table and figure into the paper's folders, so when your data changes you run the do-file again and the paper updates.

I made this because formatting tables by hand, and then doing it again every time a result changed, took more time than it should.

New to Stata, LaTeX, or GitHub? Start with my [research tutorials](https://github.com/gxstorer/research_tutorials), and come back when you're ready to start a paper.

## Start a project

1. Click the green **Use this template** button at the top of this page, then **Create a new repository**. If you don't have a GitHub account, click **Code** and then **Download ZIP**.
2. Choose **Private** if your project will use data about real people.
3. Install the packages in Stata. You only need to do this once:
   ```stata
   ssc install estout
   ssc install schemepack
   ssc install reghdfe
   ssc install ftools
   ssc install require
   ```
4. Type `display c(username)` in Stata to see your username.
5. Open `data/code/00_master.do`. Under **Project Folder**, replace `username1` with your username, and `X` with the full path to your project folder.
6. Run `00_master.do`. It uses a small example dataset about cars, and saves example tables and graphs in the `project` folder. If a package is missing, it tells you what to install.
7. Open `main.tex` in Overleaf and compile it. You should see those tables and graphs in the Results section.

You need Stata 15 or newer.

## Use your own data

Once the example works:

1. Save your data in `data/original_data`, and describe it in [`data/README.md`](data/README.md).
2. Change `01_clean.do` so that it opens your file, checks it, and saves a clean copy in `working_data`.
3. Copy `do_file_template.do` over `02_analysis.do`, and fill in your own variables. Keep the example somewhere if you want to look back at it.
4. Run `00_master.do` again. It recreates everything in order, from the original data to the tables in your paper.
5. Delete `example_cars.csv`.
6. Before you share the paper, go through my [checklist](https://github.com/gxstorer/research_tutorials/blob/main/checklist.md).

If you add another do-file, add a line for it at the bottom of `00_master.do`.

## What's in the folders

```text
├── main.tex                    The paper. It pulls in everything below
├── data/
│   ├── README.md               Where the data came from, and what the variables mean
│   ├── original_data/          Your data exactly as you received it. Never edit these files
│   ├── working_data/           Data that your code creates
│   └── code/
│       ├── 00_master.do        Runs everything in order. Start here
│       ├── 01_clean.do         Original data to clean data
│       ├── 02_analysis.do      Clean data to tables and graphs. A finished example
│       └── do_file_template.do The blank version of the analysis, for your project
└── project/
    ├── sections/               Each section of the paper, and the bibliography
    ├── tables/                 Tables that Stata creates
    └── figures/                Graphs that Stata creates
```

## How the analysis do-file works

The top of `02_analysis.do` has settings that apply to every table, such as the number of decimals and the significance stars. Change them once and every table matches. Each table then has its own settings, such as the title and column names. The do-file has a list of what each setting does, under **Local Macros**.

Most lines are laid out in four columns, so you can look down the page to find what you need:

| Command | What it works on | Details | Comment |
|---|---|---|---|
| `local` | `label` | `"table_summary"` | `// (Manual) Name of the file.` |
| `global` | `reg_decimal` | `"b(2) se(2)"` | `// (Optional) How many decimals.` |

This is only the style I use, so change it if you have your own. [How I lay out a do-file](https://github.com/gxstorer/research_tutorials/blob/main/02-clean-data/how-i-lay-out-a-do-file.md) explains the reasons for it.

The comments on the right side tell you what needs your attention:

| Label | What it means |
|---|---|
| `(Required)` | You have to change this before running the do-file |
| `(Manual)` | Change this for each table or graph |
| `(Optional)` | Change this only if you want to |
| `(NOTE)` | Extra information |

In the balance table, the first column is the group coded as 0 and the second is the group coded as 1. Make sure that your column names are in the same order.

## Working with coauthors

**Set up once**

- Invite your coauthors on GitHub under **Settings**, then **Collaborators**.
- Each person fills in their own block in `00_master.do`. Stata uses the path that matches their username, so you don't have to change each other's.
- Share the data another way, because it isn't on GitHub. Use a place that your ethics review (IRB) or data agreement allows, and write down where it is in [`data/README.md`](data/README.md). Each person copies the files into their own `original_data` folder.

**Every time you work**

1. **Pull** before you start, so that you have everyone's latest changes.
2. Make your changes, and run `00_master.do` to check that everything still works.
3. **Commit** with a short note about what you changed, then **push**.

Try not to work on the same file at the same time. Each section of the paper is a separate file, so one person can write the introduction while another works on the results. The tables and graphs are created by the code, so change the do-file instead of editing them by hand.

## Your data is not uploaded

Git ignores everything in `original_data` and `working_data`, except for the example. It also ignores common data files, such as `.dta`, `.csv`, and `.xlsx`, anywhere else in the project. This way, private data doesn't end up online by accident.

- **It can't catch everything.** A Word document with names in it, or a type of file that isn't on the list, would still be uploaded. Look at the list of files before you commit.
- **GitHub is not a backup of your data.** Keep a copy somewhere safe.
- **To share a file that is safe,** add a line at the bottom of `.gitignore` with `!` and its path, such as `!data/original_data/example_cars.csv`.

## Connect it to Overleaf

My [guide with screenshots](https://github.com/gxstorer/research_tutorials/blob/main/05-git-and-overleaf/connect-overleaf-to-github.md) shows how to sync the paper with GitHub.

## License

You can use, change, and share this template, as long as you credit me.

- **Code** (the Stata `.do` files and LaTeX `.tex` files) is under the [MIT License](LICENSE).
- **Everything else I made** (the README files and the example graphs) is under [CC BY 4.0](LICENSE-CC-BY-4.0).

The example data comes with Stata, and is not mine.

These licenses are for my template, not for your paper. **Use this template** copies both license files into your new project, so move them into a folder called `template-license`. Then nobody will think that your paper or your data is under the same terms. You can choose a license for your own work when you're ready to share it.
