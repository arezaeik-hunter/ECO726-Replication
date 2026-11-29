# Alaska Permanent Fund Dividend: Synthetic Control Replication

Replication and Python extension of Jones & Marinescu (2022), ECO 726.

## Folder layout

    PROJECT/                  <- MAIN FOLDER (run the Jupyter notebook from here)
    ├── alaska_replication_extension_python.ipynb
    ├── Data/                 IPUMS_main.dta, MORG_main.dta
    ├── Results/              created by the notebook
    └── Analysis/             <- run Stata from here
        └── alaska_replication.do

## Where to run each file

- **Stata:** run from the `Analysis/` folder. **You must update the file path in the do-file** to your own computer.
- **Jupyter notebook:** run from the **main folder** (the one containing `Analysis/` and `Data/`). No path edits needed.
