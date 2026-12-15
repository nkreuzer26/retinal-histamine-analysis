# Effect of histamine on spontaneous retinal activity

This analysis compares spiking across about 1,000 electrodes in the same retina before and after histamine.

## Data

Two 10-minute multielectrode array recordings from a 10-day-old retina, sampled at 20 kHz. The same 1,012 electrodes were recorded both times, and the second recording started about 7.5 minutes after the first one ended. The recordings are in [`data`](data). They are courtesy of Dr. Alexandre Tiriac and are shared here with permission.

| File | Contents |
| --- | --- |
| `10dayOld_preHist.h5` | 666,548 spikes detected before histamine |
| `10dayOld_postHist.h5` | 1,177,910 spikes detected after histamine |

Each spike is stored as a frame number, a channel, and an amplitude. The spikes are not sorted by neuron, so one electrode can pick up several cells.

## Analysis

`histamine_analysis.m` converts frame numbers to seconds and counts spikes on each electrode in 1 s bins. It then compares the two recordings for the whole array over time, for every electrode at once, and for each electrode's mean rate.

## Results

**Activity was 77% higher after histamine.** The whole array averaged 1,111 spikes/s before and 1,963 spikes/s after. The short bursts in both traces show many electrodes becoming active together.

![Spikes per second across the array, before and after histamine](figures/array_activity.png)

**The increase was spread across the array.** Both heat maps use the same electrode order and color scale, so each row can be compared directly.

![Heat maps of every electrode before and after histamine](figures/electrode_heatmaps.png)

**Most electrodes sped up, but not all.** Of the 946 electrodes active in both recordings, 688 were faster after histamine and 235 were slower. The median electrode fired 1.9 times as fast.

![Mean firing rate of each electrode before and after histamine](figures/electrode_rates.png)

## Limits

- This is one retina with no untreated control, so the change cannot be firmly attributed to histamine. Activity was already rising during the first recording, from 946 spikes/s in the first minute to 1,204 in the last. The first minute after histamine was higher still, at 1,995.
- No significance test was run. Electrodes in the same retina are not independent samples.

## Running the code

You need MATLAB R2020b or later. No toolboxes are required. Download the repository, open `histamine_analysis.m`, and click **Run**. The data files are included, and the figures are saved to the `figures` folder.
