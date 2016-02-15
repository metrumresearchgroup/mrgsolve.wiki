# Issues with using `mrgsolve` on Windows platforms

## Spaces in project directory path
  * __Issue__: compiling a model will not work if there are spaces in the path to the model specification file
  * __Resources__: [mrgsolve code to use alternate project directory](https://gist.github.com/kylebmetrum/97a4d81841db9b45bc7f)

__DETAILS__

For now, there should be no spaces in the (full) path to your project directory.  You can check this by running your project directory through `normalizePath`.  So, if the project directory is the current working directory, try
`normalizePath(getwd())` to see if there are spaces in the normalized path.  If so, there will likely be an error when trying to compile a model.  This will appear like there is some issue with the compiler, but it is only that the space in the path is causing problems.

The upcoming release will cause a error to be generated if spaces are found in the normalized path and I will continue to try to find a way to manage the paths a way that would allow spaces and work across platforms. This might seem to be easy to do at first glance, but the path needs to satisfy several different requirements, including the paths used in `getLoadedDLLs()`.

Until then, you can try code like the example given [here](https://gist.github.com/kylebmetrum/97a4d81841db9b45bc7f) to create a working directory that will keep `mrgsolve` happy. 
