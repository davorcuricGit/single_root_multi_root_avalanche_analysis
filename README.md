# Single and Multi-Root Avalanche Analysis

This repository contains code for generating and basic analysis of spatio-temporal avalanches.

### Data:

*sampleMask.mat* [Mask] mask for isolating only cortical regions. 

*ImgF_sample.mat* [imgf] processed sample data for use with code. 
Contains:
- Dimensions: Pixel x Time, containing only pixels within the mask
- spatially downsampled to [128 128] 
- motion artifacts removed
- can be converted to 3D X x Y x Time using embedIntoFOV.m (see code for example)


### Code Output

For a set threshold, code computes spatio-temporal clusters [1,2]. These clusters have the following properties:

- id: unique id
- size: how many pixels are part of the cluster
- duration: how many frames did the cluster last for
- start_time: frame when the cluster started 
- roots: the set of pixels identified as starting points of the avalanche
- branches: the set of pixels identified as termination points of the avalanche
- merge_flag: 0 if this avalanche is singleroot/ mergeless, 1 if the avalanche is multiroot/ merged.


#### Avalanche Statistics
Code performs logarithmic binning of avalanche sizes, splitting them according to merge_flag. 

![avalanche analysis](./figures/AvalancheAnalysis.png)
left panel: size distribution for all avalanches, with a reference slope of 1.25 included.
Middle panel: same, but for mergeless avalanches.
Right panel: same, but for merged avalanches.

#### Spatial Analysis
Avalanche roots can be spatially embedded using embedIntoFOV.m, which allows code to calculate initiation density at each point in space. The code outputs the following spatial map:

![spatial analysis](./figures/InitiationsAnalysis.png)


### Related Papers:

[1] Curic, Davor, et al. "Existence of multiple transitions of the critical state due to anesthetics." Nature Communications 15.1 (2024): 7025.

[2] Curic, Davor, et al. "Spatial-temporal analysis of neural desynchronization in sleeplike states reveals critical dynamics." Physical Review Letters 132.21 (2024): 218403.