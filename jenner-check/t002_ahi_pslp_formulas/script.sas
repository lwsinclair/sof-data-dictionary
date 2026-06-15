*******************************************************************************;
* Bundle t002_ahi_pslp_formulas
*
* Exercises the AHI and percent-sleep-time-in-respiratory-event computation
* block from scripts/prepare-sof-for-nsrr.sas (the apnea-hypopnea index and
* pslp_* formulas). The formulas are reproduced verbatim from the repo. A two-
* subject sample supplying the polysomnography event counts and average event
* durations the formulas read has been added inline so they run in isolation.
*******************************************************************************;

data sof_psg_events;
  input avcanbp avcanbp3 avcanop avcanop3 avcarbp avcarbp3 avcarop avcarop3 avhnba3 avhnbp avhnbp3 avhnoa3 avhnop avhnop3 avhrba3 avhrbp avhrbp3 avhroa3 avhrop avhrop3 avoanbp avoanbp3 avoanop avoanop3 avoarbp avoarbp3 avoarop avoarop3 canba canbp canbp3 canoa canop canop3 carba carbp carbp3 caroa carop carop3 hnrba3 hnrba4 hnrbp hnrbp3 hnrbp4 hnroa3 hnroa4 hnrop hnrop3 hnrop4 hremba3 hremba4 hrembp hrembp3 hrembp4 hroa3 hroa4 hrop hrop3 hrop4 oanba oanbp oanbp3 oanoa oanop oanop3 oarba oarbp oarbp3 oaroa oarop oarop3 slpprdp;
  datalines;
26.6 18.9 34.3 33.5 24.3 28.3 19.3 19.4 20.8 28.8 19.2 34.4 16.4 18.9 16.8 30.4 22.3 24.4 21.5 27.7 23.1 19.2 23.6 21.1 17.2 31.5 28.6 28.3 5 7 7 4 7 2 7 7 1 8 4 9 2 6 1 6 6 1 5 10 3 1 7 3 5 2 3 7 6 10 8 3 8 9 5 3 9 1 2 2 1 10 6 9 360.0
30.3 27.9 23.2 19.0 28.5 34.4 23.6 32.0 15.7 25.6 19.0 24.9 27.2 32.1 25.5 32.4 21.5 17.6 24.3 29.3 29.2 15.7 20.0 20.1 24.4 32.2 20.4 15.9 3 2 1 7 5 1 3 4 4 2 6 3 4 4 7 4 5 6 4 5 5 6 8 4 6 1 10 4 7 7 9 10 6 6 7 3 4 9 6 6 2 4 10 6 360.0
;
run;

data sof_resp_metrics;
  set sof_psg_events;

  *create new AHI variables for ICSD3;
  ahi_a0h3 = 60 * (hrembp3 + hrop3 + hnrbp3 + hnrop3 + carbp + carop + canbp + canop + oarbp + oarop + oanbp + oanop ) / slpprdp;
  ahi_a0h4 = 60 * (hrembp4 + hrop4 + hnrbp4 + hnrop4 + carbp + carop + canbp + canop + oarbp + oarop + oanbp + oanop ) / slpprdp;
  ahi_a0h3a = 60 * (hremba3 + hroa3 + hnrba3 + hnroa3 + carba + caroa + canba + canoa + oarba + oaroa + oanba + oanoa ) / slpprdp;
  ahi_a0h4a = 60 * (hremba4 + hroa4 + hnrba4 + hnroa4 + carba + caroa + canba + canoa + oarba + oaroa + oanba + oanoa ) / slpprdp;

  ahi_o0h3 = 60 * (hrembp3 + hrop3 + hnrbp3 + hnrop3 + oarbp + oarop + oanbp + oanop ) / slpprdp;
  ahi_o0h4 = 60 * (hrembp4 + hrop4 + hnrbp4 + hnrop4 + oarbp + oarop + oanbp + oanop ) / slpprdp;
  ahi_o0h3a = 60 * (hremba3 + hroa3 + hnrba3 + hnroa3 + oarba + oaroa + oanba + oanoa ) / slpprdp;
  ahi_o0h4a = 60 * (hremba4 + hroa4 + hnrba4 + hnroa4 + oarba + oaroa + oanba + oanoa ) / slpprdp;

  ahi_c0h3 = 60 * (hrembp3 + hrop3 + hnrbp3 + hnrop3 + carbp + carop + canbp + canop ) / slpprdp;
  ahi_c0h4 = 60 * (hrembp4 + hrop4 + hnrbp4 + hnrop4 + carbp + carop + canbp + canop ) / slpprdp;
  ahi_c0h3a = 60 * (hremba3 + hroa3 + hnrba3 + hnroa3 + carba + caroa + canba + canoa ) / slpprdp;
  ahi_c0h4a = 60 * (hremba4 + hroa4 + hnrba4 + hnroa4 + carba + caroa + canba + canoa ) / slpprdp;

  cent_obs_ratio = (carbp + carop + canbp + canop) / (oarbp + oarop + oanbp + oanop);
  cent_obs_ratioa = (carba + caroa + canba + canoa) / (oarba + oaroa + oanba + oanoa);

 *compute % sleep time in respiratory event types;
  *time in central apneas;
  pslp_ca0 = 
    100 * (
    ((((CARBP * AVCARBP) + (CAROP * AVCAROP) + (CANBP * AVCANBP) + (CANOP * AVCANOP)) / 60))
    /
    (SLPPRDP)
    )
    ;

  *time in obstructive apneas;
  pslp_oa0 = 
    100 * (
    ((((OARBP * AVOARBP) + (OAROP * AVOAROP) + (OANBP * AVOANBP) + (OANOP * AVOANOP)) / 60))
    /
    (SLPPRDP)
    )
    ;

  *time in all apneas (central + obstructive);
  pslp_ap0 = 
    100 * (
    ((((CARBP * AVCARBP) + (CAROP * AVCAROP) + (CANBP * AVCANBP) + (CANOP * AVCANOP)) / 60) + (((OARBP * AVOARBP) + (OAROP * AVOAROP) + (OANBP * AVOANBP) + (OANOP * AVOANOP)) / 60))
    /
    (SLPPRDP)
    )
    ;

  *time in all apneas (central + obstructive) with >=3% desaturation;
  pslp_ap3 = 
    100 * (
    ((((CARBP3 * AVCARBP3) + (CAROP3 * AVCAROP3) + (CANBP3 * AVCANBP3) + (CANOP3 * AVCANOP3))/ 60) + (((OARBP3 * AVOARBP3) + (OAROP3 * AVOAROP3) + (OANBP3 * AVOANBP3) + (OANOP3 * AVOANOP3)) / 60))
    /
    (SLPPRDP)
    )
    ;

  *time in all hypopneas;
  pslp_hp0 = 
    100 * (
    (((HREMBP*AVHRBP) + (HROP*AVHROP) + (HNRBP*AVHNBP) + (HNROP*AVHNOP)) / 60)
    /
    (SLPPRDP)
    )
    ;

  *time in all hypopneas with >=3% desaturation;
  pslp_hp3 = 
    100 * (
    (((HREMBP3*AVHRBP3) + (HROP3*AVHROP3) + (HNRBP3*AVHNBP3) + (HNROP3*AVHNOP3)) / 60)
    /
    (SLPPRDP)
    )
    ;

  *time in all hypopneas with >=3% desaturation or arousal;
  pslp_hp3a = 
    100 * (
    (((HREMBA3*AVHRBA3) + (HROA3*AVHROA3) + (HNRBA3*AVHNBA3) + (HNROA3*AVHNOA3)) / 60)
    /
    (SLPPRDP)
    )
    ;

  *time in all apneas + hypopneas w/ >=3% desaturation;
  pslp_ap0hp3 = 
    100 * (
    ((((CARBP * AVCARBP) + (CAROP * AVCAROP) + (CANBP * AVCANBP) + (CANOP * AVCANOP)) / 60) + (((OARBP * AVOARBP) + (OAROP * AVOAROP) + (OANBP * AVOANBP) + (OANOP * AVOANOP)) / 60) + (((HREMBP3*AVHRBP3) + (HROP3*AVHROP3) + (HNRBP3*AVHNBP3) + (HNROP3*AVHNOP3)) / 60))
    /
    (SLPPRDP)
    )
    ;

  *time in all apneas + hypopneas w/ >=3% desaturation or arousal;
  pslp_ap0hp3a = 
    100 * (
    ((((CARBP * AVCARBP) + (CAROP * AVCAROP) + (CANBP * AVCANBP) + (CANOP * AVCANOP)) / 60) + (((OARBP * AVOARBP) + (OAROP * AVOAROP) + (OANBP * AVOANBP) + (OANOP * AVOANOP)) / 60) + (((HREMBA3*AVHRBA3) + (HROA3*AVHROA3) + (HNRBA3*AVHNBA3) + (HNROA3*AVHNOA3)) / 60))
    /
    (SLPPRDP)
    )
    ;
run;

proc print data=sof_resp_metrics;
  var ahi_a0h3 ahi_a0h4 ahi_o0h3 ahi_c0h3 cent_obs_ratio
      pslp_ca0 pslp_oa0 pslp_ap0 pslp_hp0 pslp_ap0hp3;
run;
