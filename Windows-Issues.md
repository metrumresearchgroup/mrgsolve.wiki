# Issues with using `mrgsolve` on Windows platforms

## Spaces in project directory path
For now, there should be no spaces in the (full) path to your project directory.  You can check this by running your project directory through `normalizePath`.  So, if the project directory is the current working directory, try
`normalizePath(getwd())` to see if there are spaces in the normalized path.  If so, there will likely be an error when trying to compile a model.  
