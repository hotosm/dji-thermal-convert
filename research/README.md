# Mapping heat in Freetown

Where would cool roofs, shade or more trees make the biggest difference in
Freetown? Drone thermal photos show detail at 10 cm to 1 m, but we can only
fly small areas. Satellite imagery covers the whole city, with pixels about
70–100 m across or as large as 1 km. Can we use both to make a better map?

> [!NOTE]
> Opus 5.5 wrote this summary of 22 papers and reports and NASA's VITALS
> tutorials. It drafted the proposed trial from our questions. We still
> need to try the method in the field. Check key numbers against the
> original sources before relying on them.

## What the research says

Thermal cameras measure how hot surfaces such as roofs and roads get.
The papers call this **land surface temperature** (LST). A roof can be
10 °C or more warmer than the air at midday. To decide where to act, we'd
also need to know who lives there and who's most vulnerable to heat
(`2021_tong`, `2025_jones`).

**Thermal sharpening**, or downscaling, uses a detailed visual image to
estimate how heat varies within each larger thermal pixel. Older methods
like TsHARP use a measure of how green the ground is. Models like DMS
(available as `pyDMS`) and PGDM can use more of the image and did better
in the comparisons summarised here.

- Studies report errors of around 1 °C when sharpening satellite imagery
  by 2–16×. Accuracy drops as you try to recover more detail, and estimates
  finer than about 60 m are often unreliable (`2012_gao`, `2019_huryna`,
  `2021_lacerda`, `2025_zhang`).
- Roads, bare ground, metal, buildings, water and shadows are tricky to
  estimate. The hottest spots can come out too cool. One study found errors
  of 3–4 °C when it checked estimates against airborne thermal imagery
  (`2012_gao`, `2020_bellvert`).
- Similar-looking surfaces can heat up differently. Think of wet and dry
  pavement, or metal and concrete. Time of day, weather and season matter
  too (`2025_zhang`, `2026_bouaziz`, `2022_yang`).
- Sharpening the drone thermal imagery itself can copy details like road
  markings into the temperature map. The original drone imagery gives us
  enough detail for this trial.

## What we'd try in Freetown

Take colour photos across the study area and collect thermal photos at a
handful of sites. Use those sites to learn which surfaces tend to get hot.
That might give us a useful ranking across the city, but a model trained
on one day can get the temperatures wrong on another. For a map in °C,
we'd test whether matching each area's average to a same-day satellite
reading keeps the estimates closer to what was measured. DMS uses a
similar idea (`2012_gao`).

1. **Collect imagery on clear mornings in the dry season.** Take colour
   photos across the study area and thermal photos at 5–10 sites. Include
   metal-roof settlements, concrete buildings, vegetated hillsides and
   bare or industrial ground. Fly thermal near the Landsat pass (about
   10:30), get the matching Landsat 8/9 data and use ECOSTRESS if
   available. Put out a few air temperature and humidity loggers.
2. **Prepare the images.** Stitch the photos into colour and thermal maps
   in OpenDroneMap and line them up. Set emissivity by surface type where
   possible, since metal roofs can read too cool. At least flag metal roofs
   and mask out water.
3. **Compare three approaches.** Start with regression trees or a random
   forest for the drone models. Keep some thermal sites for testing.

   | Approach | What goes in | What comes out |
   | --- | --- | --- |
   | A. Drone colour | Colour photos, plus texture, shade or building heights if available | A ranking of surfaces by how hot they tend to get |
   | B. Drone colour and satellite temperatures | Same inputs as A, with estimates adjusted to match satellite readings | Surface temperature (°C) |
   | C. Satellite only | Sentinel-2 and satellite temperatures, sharpened to 10–30 m with `pyDMS` | Surface temperature (°C) |

4. **Check the maps against the sites we held back.** Do we find the hottest
   10% of spots? For maps in °C, aim for an error of 2 °C or less and check
   by surface type, especially on metal roofs. Check whether temperatures
   match the satellite when averaged to its pixel size. See whether the
   hotspot rankings hold up on another day.
5. **Use the results to pick sites.** Combine the heat map with population
   and vulnerability data. Fly thermal over the chosen sites before and
   after the work to see what changed.

If A ranks hotspots well, we can use it as a first pass and label it as an
estimate. If B improves on C, we'll have a reason to collect citywide drone
photos. If C does well enough, we can save the drone flights for places
where we need more detail or want to check the map.

We still need to work out how many thermal sites to fly, whether afternoon
ECOSTRESS passes catch peak heat better and how big the errors are on metal
roofs. The papers below leave open whether colour imagery alone can predict
temperatures at drone resolution or rank heat by roof type. Record the
flight time and weather, and label temperature maps as **surface temperature**.

## Bibliography

Full texts are kept locally as `research/<key>.txt` but are gitignored (licences
vary). Fetch the originals from the links below. Keys are
`YYYY_firstauthor_short-title`.

### Thermal sharpening (satellite)

- **2012_gao_data-mining-sharpener**: Gao, F., Kustas, W.P., Anderson, M.C. (2012). A Data Mining Approach for Sharpening Thermal Satellite Imagery over Land. *Remote Sensing* 4, 3287–3319. https://doi.org/10.3390/rs4113287
- **2014_bayala_enhanced-sharpening-edge-difference**: Bayala, M.I., Rivas, R.E. (2014). Enhanced sharpening procedures on edge difference and water stress index basis over heterogeneous landscape of sub-humid region. *Egyptian J. Remote Sensing and Space Science* 17, 17–27. https://doi.org/10.1016/j.ejrs.2014.05.002
- **2019_huryna_tsharp-sentinel3-sentinel2**: Huryna, H., Cohen, Y., Karnieli, A., et al. (2019). Evaluation of TsHARP Utility for Thermal Sharpening of Sentinel-3 Satellite Images Using Sentinel-2 Visual Imagery. *Remote Sensing* 11, 2304. https://doi.org/10.3390/rs11192304
- **2020_bellvert_tseb-sentinel-vineyard**: Bellvert, J., et al. (2020). Feasibility of Using the Two-Source Energy Balance Model (TSEB) with Sentinel-2 and Sentinel-3 Images to Analyze the Spatio-Temporal Variability of Vine Water Status in a Vineyard. *Remote Sensing* 12, 2299. https://doi.org/10.3390/rs12142299
- **2021_lacerda_tsharp-modis-field-scale**: Lacerda, L.N., Cohen, Y., Snider, J., et al. (2021). Field Scale Assessment of the TsHARP Technique for Thermal Sharpening of MODIS Satellite Images Using VENµS and Sentinel-2-Derived NDVI. *Remote Sensing* 13, 1155. https://doi.org/10.3390/rs13061155
- **2022_dahiru_tsharp-klang-malaysia**: Dahiru, M.Z., Hashim, M., Hassan, N. (2022). Sharpening of Thermal Satellite Imagery from Klang Industrial Area in Peninsular Malaysia Using the TsHARP Approach. *ISPRS Archives* XLVI-4/W3-2021, 87–102. https://doi.org/10.5194/isprs-archives-XLVI-4-W3-2021-87-2022

### LST fusion and deep-learning downscaling

- **2022_yang_scale-separating-lst-fusion**: Yang, Y., Lee, X. (2022). A Scale-Separating Framework for Fusing Satellite Land Surface Temperature Products. *Remote Sensing* 14, 983. https://doi.org/10.3390/rs14040983
- **2025_zhang_pgdm-lst-downscaling**: Zhang, H., Tang, B.-H., Hu, T., et al. (2025). PGDM: Physically guided diffusion model for land surface temperature downscaling. arXiv:2511.05964. https://arxiv.org/abs/2511.05964
- **2026_bouaziz_dl-lst-fusion-survey**: Bouaziz, S., Hafiane, A., Canals, R., Nedjai, R. (2026). Deep Learning for Spatio-Temporal Fusion in Land Surface Temperature Estimation: A Comprehensive Survey, Experimental Analysis, and Future Trends. *Remote Sensing* 18, 289. https://doi.org/10.3390/rs18020289

### RGB-guided thermal super-resolution

- **2018_almasri_multimodal-fusion-thermal-sr**: Almasri, F., Debeir, O. (2018). Multimodal Sensor Fusion in Single Thermal Image Super-Resolution. arXiv:1812.09276. https://arxiv.org/abs/1812.09276
- **2020_gupta_pyramidal-edge-guided-thermal-sr**: Gupta, H., Mitra, K. (2020). Pyramidal Edge-maps and Attention based Guided Thermal Super-resolution. arXiv:2003.06216. https://arxiv.org/abs/2003.06216
- **2020_wang_multimodal-sensor-sr-fusion**: Wang, F., Yang, J., Cao, Y., et al. (2020). Boosting Image Super-Resolution via Fusion of Complementary Information Captured by Multi-Modal Sensors. arXiv:2012.03417. https://arxiv.org/abs/2012.03417
- **2024_arnold_swinfusr-guided-thermal-sr**: Arnold, C., Jouvet, P., Seoud, L. (2024). SwinFuSR: an image fusion-inspired model for RGB-guided thermal image super-resolution. arXiv:2404.14533. https://arxiv.org/abs/2404.14533 (code: https://github.com/VisionICLab/SwinFuSR)
- **2024_kasliwal_lapgsr-guided-thermal-sr**: Kasliwal, A., Gakhar, I., Kamani, A., et al. (2024). LapGSR: Laplacian Reconstructive Network for Guided Thermal Super-Resolution. arXiv:2411.07750. https://arxiv.org/abs/2411.07750
- **2024_zhao_gdnet-uav-thermal-sr**: Zhao, Z., Gu, J., Li, C., et al. (2024). Guidance Disentanglement Network for Optics-Guided Thermal UAV Image Super-Resolution. arXiv:2410.20466. https://arxiv.org/abs/2410.20466
- **2025_chen_3m-ti-mobile-thermal-diffusion**: Chen, M., Yuan, X., et al. (2025). 3M-TI: High-Quality Mobile Thermal Imaging via Calibration-free Multi-Camera Cross-Modal Diffusion. arXiv:2511.19117. https://arxiv.org/abs/2511.19117
- **2026_liu_uav-thermal-sr-diffusion**: Liu, D., Sun, M., Wang, X., Ke, K.C. (2026). Unsupervised Super-Resolution for UAV Thermal Imagery via Diffusion Models with Emissivity-Guided Texture Transfer. *Remote Sensing* 18, 815. https://doi.org/10.3390/rs18050815
- **2026_zhao_pcnet-uav-thermal-sr**: Zhao, Z., Peng, F., Yan, J., et al. (2026). Physics-Constrained Cross-Resolution Enhancement Network for Optics-Guided Thermal UAV Image Super-Resolution. arXiv:2601.03526. https://arxiv.org/abs/2601.03526

### Urban heat context

- **2021_tong_urban-heat-global-health**: Tong, S., Prior, J., McGregor, G., Shi, X., Kinney, P. (2021). Urban heat: an increasing threat to global health. *BMJ* 375, n2467. https://doi.org/10.1136/bmj.n2467 (PMC8543181)
- **2024_fuhrmann_urban-heat-mapping-campaigns**: Fuhrmann, C., Robinson, A., Konrad, C., Bhatia, A. (2024). From Data to Action: How Urban Heat Mapping Campaigns Can Expose Vulnerabilities and Inform Local Heat Policy. *Bull. Amer. Meteor. Soc.* 105, E2078–E2084. https://doi.org/10.1175/BAMS-D-24-0230.1
- **2025_jones_urban-heat-risks-interventions**: Jones, N.K.W. (2025). Urban Heat: Assessing Risks and Identifying Interventions. City Climate Finance Gap Fund Technical Note. World Bank.
- **2025_worldbank_urban-heat-management-handbook**: World Bank (2025). Handbook on Urban Heat Management in the Global South. World Bank.

### Code and tutorials

- **VITALS**: NASA (2023–2026). VSWIR Imaging and Thermal Applications, Learning, and Science. https://github.com/nasa/VITALS (a trimmed local copy in `research/VITALS/` is gitignored)
- **pyDMS**: Python implementation of the Data Mining Sharpener. https://github.com/radosuav/pyDMS

### Other papers (paywalled)

- Agam, N., Kustas, W.P., Anderson, M.C., Li, F., Neale, C.M.U. (2007). A vegetation index based technique for spatial sharpening of thermal imagery (TsHARP). *Remote Sensing of Environment* 107, 545–558. https://doi.org/10.1016/j.rse.2006.10.006
- Kustas, W.P., Norman, J.M., Anderson, M.C., French, A.N. (2003). Estimating subpixel surface temperatures and energy fluxes from the vegetation index–radiometric temperature relationship (DisTrad). *Remote Sensing of Environment* 85, 429–440. https://doi.org/10.1016/S0034-4257(03)00036-1
- Essa, W., Verbeiren, B., van der Kwast, J., Van de Voorde, T., Batelaan, O. (2012). Evaluation of the DisTrad thermal sharpening methodology for urban areas. *Int. J. Applied Earth Observation and Geoinformation* 19, 163–172. https://doi.org/10.1016/j.jag.2012.05.010
- Pu, R., Bonafoni, S. (2023). Thermal infrared remote sensing data downscaling investigations: An overview on current status and perspectives. *Remote Sensing Applications: Society and Environment* 29, 100921. https://doi.org/10.1016/j.rsase.2023.100921
- Yoo, C., et al. (2020). Spatial Downscaling of MODIS Land Surface Temperature: Recent Research Trends, Challenges, and Future Directions. *Korean J. Remote Sensing*. https://koreascience.kr/article/JAKO202024758672080.page
- SMU Ink, soss_research item 3048: https://ink.library.smu.edu.sg/soss_research/3048/ (blocked by bot protection; title not confirmed)
