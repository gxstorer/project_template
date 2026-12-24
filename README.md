# Project Template

A blank research project with the folders, do-files, and paper already set up. Stata saves every table and figure into the paper's folders, so when your data changes you run the do-file again and the paper updates.

I made this because formatting tables by hand, and then doing it again every time a result changed, took more time than it should.

New to Stata, LaTeX, or GitHub? Start with my [research tutorials](https://github.com/gxstorer/research_tutorials), and come back when you're ready to start a paper.

## Start a project

1. Click the green **Use this template** button at the top of this page, then **Create a new repository**. If you don't have a GitHub account, click **Code** and then **Download ZIP**.
2. Choose **Private** if your project will use data about real people.
3. Open `data/code/template_demo.do` in Stata. Find the line `cd "X"` and replace the `X` with the full path to your project folder.
4. Install the packages. You only need to do this once:
   ```stata
   ssc install estout
   ssc install schemepack
   ssc install reghdfe
   ssc install ftools
   ```
5. Run the do-file. It uses the car dataset that comes with Stata, and saves example tables and graphs in the `project` folder.
6. Open `main.tex` in Overleaf and compile it. You should see those tables and graphs in the Results section.

Once that works, use `data/code/do_file_template.do` for your own project.

## What's in the folders

```text
├── main.tex                    The paper. It pulls in everything below
├── data/
│   ├── original_data/          Your data exactly as you received it. Never edit these files
│   ├── working_data/           Data that your code creates
│   └── code/
│       ├── template_demo.do    A finished example. Start here
│       └── do_file_template.do The blank version for your project
└── project/
    ├── sections/               Each section of the paper, and the bibliography
    ├── tables/                 Tables that Stata creates
    └── figures/                Graphs that Stata creates
```

## How the do-file works

The top of the do-file has settings that apply to every table, such as the number of decimals and the significance stars. Change them once and every table matches. Each table then has its own settings, such as the title and column names.

The comments on the right side tell you what needs your attention:

| Label | What it means |
|---|---|
| `(Required)` | You have to change this before running the do-file |
| `(Manual)` | Change this for each table or graph |
| `(Optional)` | Change this only if you want to |
| `(NOTE)` | Extra information |

In the balance table, the first column is the group coded as 0 and the second is the group coded as 1. Make sure that your column names are in the same order.

## Your data is not uploaded

Git ignores everything in `original_data` and `working_data`, so that private data doesn't end up online by accident. This also means that GitHub is not a backup of your data, so keep a copy somewhere safe.

If your data is safe to share, delete the data section at the bottom of the `.gitignore` file.

## Connect it to Overleaf

My [guide with screenshots](https://github.com/gxstorer/research_tutorials/blob/main/05-git-and-overleaf/connect-overleaf-to-github.md) shows how to sync the paper with GitHub.

## License

You can use, change, and share this template, as long as you credit me.

- **Code** (the Stata `.do` files and LaTeX `.tex` files) is under the [MIT License](LICENSE).
- **Everything else I made** (this README and the example graphs) is under [CC BY 4.0](LICENSE-CC-BY-4.0).

These licenses are for my template, not for your paper. **Use this template** copies both license files into your new project, so move them into a folder called `template-license`. Then nobody will think that your paper or your data is under the same terms. You can choose a license for your own work when you're ready to share it.
