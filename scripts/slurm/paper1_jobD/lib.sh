# shellcheck shell=bash
# Paper-1 Job D (#257): Job C repeated with the atmospheric CO2 in micro-atm (PCO2_ATM_UATM=1). Arm environments,
# built and ASSERTED from arms.tsv. Design: docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md.
# A copy of paper1_jobC/lib.sh, which stays as pinned for Job C. Run diff on the two files to see every change:
#   1. this header (title, design file, this list, the files that source it, step 3 of the build below);
#   2. own output root P1_JOBD=$P1_ROOT/jobD_<GIT_SHA> (replaces P1_JOBC; run.sbatch adds _s<first seed>), own arm
#      table paper1_jobD/arms.tsv, and Job C as constants: P1_JOBC_SHA=fcb42eb and P1_JOBC_REF=$P1_ROOT/jobC_fcb42eb
#      (Job C's roots are ${P1_JOBC_REF}_s200 and ${P1_JOBC_REF}_s250);
#   3. PCO2_ATM_UATM added to P1_KEYS, so it is unset for every arm first;
#   4. PCO2_ATM_UATM=1 appended to the base P1_NEW (every arm) and PCO2_ATM_UATM= (unset) appended to
#      P1_MACRO_LEGACY, so A10_leg_fs and A11_leg_null run exactly as in Job C. p1_env applies P1_NEW before the
#      row's macros and p1_apply unsets a key given an empty value, so the legacy macro removes the switch again;
#      p1_diff_vs_a1 then counts PCO2_ATM_UATM as a declared difference from A1 on A10/A11 (the legacy macro names
#      it) and as no difference on every other arm;
#   5. p1_env refuses a flagship config that sets PCO2_ATM_UATM (as paper1_pco2test/lib.sh);
#   6. p1_assert: PCO2_ATM_UATM must be unset on A10_*/A11_* and exactly 1 on every other arm;
#   7. the artifact check requires the recorded pco2_atm_uatm (True on every arm except A10/A11, False there) and,
#      for every AOI, the recorded pco2_atm_range_per_aoi: within [200, 600] micro-atm when True, below 0.01 (atm)
#      when False (the code of paper1_pco2test/lib.sh);
#   8. the provenance line records pco2_atm_uatm.
# Nothing else changes: staging, verification (same manifest, same pre-registered md5s), markers, p1_diff_vs_a1 and
# p1_run_chunk are as in Job C.
#
# Sourced by stage.sbatch, check.sbatch, run.sbatch and grade.sbatch of this directory. Requires
# P1_TREE (the code tree, the submit directory) to be set before sourcing.
#
# Every arm is built the same way, so an arm can differ from A1 only where arms.tsv says:
#   1. unset EVERY environment variable the runner or darwindiff reads (P1_KEYS, generated from
#      the source by grep), so nothing from the submit shell or a previous arm survives;
#   2. source scripts/configs/flagship_geo1.sh and check it is the flagship;
#   3. apply P1_NEW (time reading, exact iron term, main time step, growth bounds 0.2-10 d, clamp counter,
#      atmospheric CO2 in micro-atm);
#   4. apply the row's overrides.
# p1_assert then checks the result against the arm's declared meaning (reading, window, bounds,
# null, AOIs, anchors), and p1_diff_vs_a1 checks that the keys differing from A1 are exactly the
# keys the row overrides. A missing N_STEPS, a stale DT_DAYS or a leftover light factor fails.

P1_ROOT=/scratch/USER/paper1rerun
# One output root per code tree, so a resubmission under a new tree can never mix with an old one.
P1_JOBD=$P1_ROOT/jobD_$(cat "$P1_TREE/GIT_SHA" 2>/dev/null || echo nosha)   # run.sbatch adds _s<first seed>
P1_ARMS_TSV=$P1_TREE/scripts/slurm/paper1_jobD/arms.tsv
P1_CFG=$P1_TREE/scripts/configs/flagship_geo1.sh
P1_SNAP=$HOME/DarwinDiff/snapshots/dd_gat_prove   # read-only source of IC caches + Daniels file
# Job C (tree fcb42eb), which Job D repeats with the unit corrected: its roots are ${P1_JOBC_REF}_s200 (main run)
# and ${P1_JOBC_REF}_s250 (replication); its staged tree is $P1_ROOT/tree_$P1_JOBC_SHA.
P1_JOBC_SHA=fcb42eb
P1_JOBC_REF=$P1_ROOT/jobC_${P1_JOBC_SHA}

# Every env var read by scripts/run_v3.0_joint_multi_aoi.py and src/darwindiff/*.py (grep of
# os.environ at commit time), the per-AOI families for the three AOIs, the levers added for this
# rerun, and GROWTH_LIGHT_FACTOR (October's light lever; NOT ported, must never be set).
P1_KEYS=(
  ALK_ABS_SOURCE ALK_ABS_W AOIS AOI_ID_CHANNEL AOI_PARAM_WEIGHTS A_E_EPPLEY BLACK_ALPFE_W
  CHL1_W_EXTRA CHL2_W_EXTRA CLAMP_COUNT COCCOLITH_ONLY CONSISTENCY_LAMBDA DANIELS_DEPTH_MAX
  DANIELS_RPICPOC_W DARWIN_IC DARWIN_PATTERN_W DD_ALPFE_HI DD_BIGGROW_BOUNDS
  DD_SMALLGROW_BOUNDS DINN_HIDDEN_DIM DT_DAYS DUST_ANCHOR_MU DUST_ANCHOR_SIGMA DUST_ANCHOR_W
  F_CO2_ABS_W GATING_POLICY GEOTRACES_HOLDOUT_FRAC GEOTRACES_HOLDOUT_SEED GEOTRACES_POC_SUB_W
  GEOTRACES_SUB_DEPTH_MAX GEOTRACES_SUB_DEPTH_MIN GEOTRACES_SUB_W GEOTRACES_W GLOBAL_SCALAR
  GROWTH_AS_TIMES GROWTH_LIGHT_FACTOR JOINT_RECOVERY_MODE K_WANNINKHOF MLD_CHANNEL
  NATIVE_BUILD_ITERS NATIVE_RES NB23_BATCH_SEEDS NB23_FET_WEIGHT NB23_LR NB23_N_EPOCHS
  NB23_PINN_TYPE NB23_PINN_WEIGHT NB23_SKIP_JSON_WRITE N_STEPS PARAM_LOG_SCALE PER_AOI_DINN
  PER_PARAM PIC_ABS_W PINN_DFE2_W POC_ABS_W POC_SUB_W POINTWISE POOL_PARAMS POSI_DARWIN_W
  POSI_DEPTH_MAX POSI_W PRIMPROD_W RATIO_MAX RATIO_SCHED_START RATIO_W RPICPOC_ANCHOR_SOURCE
  RPP_ENV RPP_G_NORM RPP_OMEGA_K RPP_OMEGA_P RPP_T_OPT RPP_T_WIDTH R_PIC_DISSOL
  SAVE_PER_CELL_SEEDS TIME_MEAN_LOSS TWIN_ANCHORS TWIN_LONG_STEPS TWIN_TARGET T_REF_EPPLEY
  USE_EPPLEY_T USE_MEHRBACH_K1K2 W_SINK_PIC
  PINN_DFE1_EXACT FIXED_PFT_RATES_LEGACY TWIN_NOISE
  PCO2_ATM_UATM
  WIND_CHANNEL SSS_CHANNEL PCO2_CHANNEL CO2FLUX_CHANNEL
  AOI_W_EQPAC AOI_W_NATLSUBPOLAR AOI_W_SOUTHERNOCEANPAC
  DANIELS_AOI_W_EQPAC DANIELS_AOI_W_NATLSUBPOLAR DANIELS_AOI_W_SOUTHERNOCEANPAC
  RATIO_AOI_W_EQPAC RATIO_AOI_W_NATLSUBPOLAR RATIO_AOI_W_SOUTHERNOCEANPAC
  FET_AOI_W_EQPAC FET_AOI_W_NATLSUBPOLAR FET_AOI_W_SOUTHERNOCEANPAC
)
# Unset too, but not compared across arms (paths and per-task values).
P1_PATH_KEYS=(DARWIN_DATA_ROOT GEOTRACES_DATA_ROOT OUTPUT_DIR NB23_SEEDS TORCH_COMPILE_BATCHED
  DD_PROVENANCE_FILES)

# ---------------------------------------------------------------- THE growth-map switch (O1)
# The bounding map of Smallgrow/Biggrow on every NEW-reading arm. ONE line decides it:
#   linear  -> PARAM_LOG_SCALE unset (every published run)
#   log     -> PARAM_LOG_SCALE=Smallgrow,Biggrow (owner, 2026-12-16; the frozen setting)
# The legacy arms A10/A11 are ALWAYS linear (P1_MACRO_LEGACY unsets the key). p1_assert and the
# artifact check follow this switch.
P1_GROWTH_MAP_FROZEN=log
# A smoke or check job may pass P1_GROWTH_MAP to exercise the other setting; run.sbatch refuses
# any value other than P1_GROWTH_MAP_FROZEN.
P1_GROWTH_MAP=${P1_GROWTH_MAP:-$P1_GROWTH_MAP_FROZEN}
case $P1_GROWTH_MAP in
  linear) P1_PLS_NEW= ;;
  log)    P1_PLS_NEW=Smallgrow,Biggrow ;;
  *) echo "P1 CONFIG FAIL: P1_GROWTH_MAP=$P1_GROWTH_MAP (linear|log)" >&2; return 3 ;;
esac

# Main time step, and the one of the DT-check arm A9.
P1_DT_MAIN=0.0625 P1_N_MAIN=800
P1_DT_CHECK=0.125 P1_N_CHECK=400
# Job D: the atmospheric CO2 in micro-atm on every arm (PCO2_ATM_UATM=1 in P1_NEW); the legacy macro unsets it again.
P1_NEW="GROWTH_AS_TIMES=1 DT_DAYS=$P1_DT_MAIN N_STEPS=$P1_N_MAIN PINN_DFE1_EXACT=1 DD_SMALLGROW_BOUNDS=0.2,10 DD_BIGGROW_BOUNDS=0.2,10 CLAMP_COUNT=1 PARAM_LOG_SCALE=$P1_PLS_NEW PCO2_ATM_UATM=1"
P1_MACRO_LEGACY="PINN_DFE1_EXACT= GROWTH_AS_TIMES=0 DT_DAYS= N_STEPS=200 DD_SMALLGROW_BOUNDS= DD_BIGGROW_BOUNDS= PARAM_LOG_SCALE= PCO2_ATM_UATM="
P1_MACRO_NULL="NB23_LR=0 NB23_N_EPOCHS=1"
P1_MACRO_DTCHECK="DT_DAYS=$P1_DT_CHECK N_STEPS=$P1_N_CHECK"
# Section 5a, read back from the July obsonly_mld_litic artifact. GEOTRACES_W, GEOTRACES_SUB_W,
# DANIELS_RPICPOC_W and POSI_W are already 1 in the flagship config and stay 1.
P1_MACRO_OBS="DARWIN_PATTERN_W=0 POC_SUB_W=0 CHL1_W_EXTRA=0 NB23_PINN_WEIGHT=0 DARWIN_IC=0 MLD_CHANNEL=1"

p1_die() { echo "P1 CONFIG FAIL: $*" >&2; return 3; }

p1_tags() { grep -v '^#' "$P1_ARMS_TSV" | cut -f1; }
p1_row() { grep -v '^#' "$P1_ARMS_TSV" | awk -F'\t' -v t="$1" '$1==t'; }
p1_null_of() { p1_row "$1" | cut -f2; }
p1_overrides() {  # expanded override list of an arm
  local raw out="" tok
  raw=$(p1_row "$1" | cut -f3)
  [ -n "$raw" ] || { p1_die "unknown arm $1"; return 3; }
  for tok in $raw; do
    case $tok in
      -) ;;
      LEGACY) out="$out $P1_MACRO_LEGACY" ;;
      NULL) out="$out $P1_MACRO_NULL" ;;
      DTCHECK) out="$out $P1_MACRO_DTCHECK" ;;
      OBS) out="$out $P1_MACRO_OBS" ;;
      *=*) out="$out $tok" ;;
      *) p1_die "bad override token '$tok' in arm $1"; return 3 ;;
    esac
  done
  echo "$out"
}
p1_apply() {
  local kv k v
  for kv in $1; do
    k=${kv%%=*}; v=${kv#*=}
    if [ -z "$v" ]; then unset "$k"; else export "$k=$v"; fi
  done
}

p1_env() {  # build arm $1's environment in the CURRENT shell
  local tag=$1 k chk want got ov
  for k in "${P1_KEYS[@]}" "${P1_PATH_KEYS[@]}"; do unset "$k"; done
  [ -f "$P1_CFG" ] || { p1_die "missing $P1_CFG"; return 3; }
  # shellcheck disable=SC1090
  source "$P1_CFG"
  for chk in POSI_W=1 USE_EPPLEY_T=1 AOI_W_EQPAC=1 AOI_W_NATLSUBPOLAR=2 AOI_W_SOUTHERNOCEANPAC=2 \
             DANIELS_RPICPOC_W=1 RATIO_W=0 GLOBAL_SCALAR=0 NB23_LR=5e-3 NB23_N_EPOCHS=2000 \
             N_STEPS=200 DARWIN_IC=1 MLD_CHANNEL=0 DARWIN_PATTERN_W=1 POC_SUB_W=3 \
             CHL1_W_EXTRA=3 NB23_PINN_WEIGHT=3 GEOTRACES_W=1 GEOTRACES_SUB_W=1 \
             AOIS=eqpac,natlsubpolar,southernoceanpac; do
    k=${chk%%=*}; want=${chk#*=}; got=${!k-<unset>}
    [ "$got" = "$want" ] || { p1_die "flagship config drift: $k=$got, expected $want"; return 3; }
  done
  # The flagship config must not set the switch itself: it is set ONLY by P1_NEW (and unset by the legacy macro).
  [ -z "${PCO2_ATM_UATM+x}" ] || { p1_die "flagship config sets PCO2_ATM_UATM=$PCO2_ATM_UATM"; return 3; }
  export DARWIN_DATA_ROOT=$HOME/dd_data/ecco_darwin_v5 GEOTRACES_DATA_ROOT=$HOME/dd_data/geotraces
  export TORCH_COMPILE_BATCHED=${P1_COMPILE:-1}
  p1_apply "$P1_NEW"
  ov=$(p1_overrides "$tag") || return 3
  p1_apply "$ov"
}

p1_dump() {  # KEY=VALUE for every compared key, <unset> where unset
  local k
  for k in "${P1_KEYS[@]}"; do printf '%s=%s\n' "$k" "${!k-<unset>}"; done
}

p1_assert() {  # the arm's declared meaning, checked on the built environment
  local tag=$1 dt win pls want
  case ${GROWTH_AS_TIMES-<unset>} in 0|1) ;; *) p1_die "$tag: GROWTH_AS_TIMES=${GROWTH_AS_TIMES-<unset>}"; return 3;; esac
  [ -n "${N_STEPS-}" ] || { p1_die "$tag: N_STEPS unset"; return 3; }
  dt=${DT_DAYS:-0.25}
  win=$(awk -v n="$N_STEPS" -v d="$dt" 'BEGIN{printf "%.9g", n*d}')
  [ "$win" = "50" ] || { p1_die "$tag: window N_STEPS*DT = $N_STEPS*$dt = $win d, not 50"; return 3; }
  [ -z "${GROWTH_LIGHT_FACTOR+x}" ] || { p1_die "$tag: GROWTH_LIGHT_FACTOR is set (light 1.0 = no factor)"; return 3; }
  [ -z "${DD_ALPFE_HI+x}" ] || { p1_die "$tag: DD_ALPFE_HI is set"; return 3; }
  case $tag in A10_*|A11_*) pls= ;; *) pls=$P1_PLS_NEW ;; esac
  [ "${PARAM_LOG_SCALE:-}" = "$pls" ] \
    || { p1_die "$tag: PARAM_LOG_SCALE='${PARAM_LOG_SCALE:-}', growth map $P1_GROWTH_MAP expects '$pls'"; return 3; }
  [ "${CLAMP_COUNT-}" = 1 ] || { p1_die "$tag: CLAMP_COUNT not 1"; return 3; }
  [ -z "${FIXED_PFT_RATES_LEGACY+x}" ] || { p1_die "$tag: FIXED_PFT_RATES_LEGACY is set"; return 3; }
  case $tag in A10_*|A11_*) want=unset ;; *) want=1 ;; esac
  [ "${PINN_DFE1_EXACT-unset}" = "$want" ] || { p1_die "$tag: PINN_DFE1_EXACT=${PINN_DFE1_EXACT-unset}, expected $want"; return 3; }
  case $tag in A19_*) want=0.1 ;; A20_*) want=0.3 ;; *) want=unset ;; esac
  [ "${TWIN_NOISE-unset}" = "$want" ] || { p1_die "$tag: TWIN_NOISE=${TWIN_NOISE-unset}, expected $want"; return 3; }
  case $tag in A10_*|A11_*) want=unset ;; *) want=1 ;; esac
  [ "${PCO2_ATM_UATM-unset}" = "$want" ] || { p1_die "$tag: PCO2_ATM_UATM=${PCO2_ATM_UATM-unset}, expected $want"; return 3; }
  case $tag in
    A10_*|A11_*)
      [ "$GROWTH_AS_TIMES" = 0 ] && [ -z "${DT_DAYS+x}" ] && [ "$N_STEPS" = 200 ] \
        && [ -z "${DD_SMALLGROW_BOUNDS+x}" ] && [ -z "${DD_BIGGROW_BOUNDS+x}" ] \
        || { p1_die "$tag: legacy arm must be rate reading, DT unset (0.25), 200 steps, registry bounds"; return 3; } ;;
    *)
      [ "$GROWTH_AS_TIMES" = 1 ] && [ "${DD_SMALLGROW_BOUNDS-}" = 0.2,10 ] && [ "${DD_BIGGROW_BOUNDS-}" = 0.2,10 ] \
        || { p1_die "$tag: time-reading arm needs GROWTH_AS_TIMES=1 and growth bounds 0.2,10"; return 3; }
      [ -n "${DT_DAYS-}" ] || { p1_die "$tag: DT_DAYS unset on a time-reading arm"; return 3; }
      case $tag in
        A9_*) [ "$DT_DAYS" = "$P1_DT_CHECK" ] && [ "$N_STEPS" = "$P1_N_CHECK" ] || { p1_die "$tag: DT-check arm is $P1_DT_CHECK / $P1_N_CHECK"; return 3; } ;;
        *)    [ "$DT_DAYS" = "$P1_DT_MAIN" ] && [ "$N_STEPS" = "$P1_N_MAIN" ] || { p1_die "$tag: DT $P1_DT_MAIN / $P1_N_MAIN expected"; return 3; } ;;
      esac ;;
  esac
  case $tag in
    *_null) [ "$NB23_LR" = 0 ] && [ "$NB23_N_EPOCHS" = 1 ] || { p1_die "$tag: null needs NB23_LR=0 NB23_N_EPOCHS=1"; return 3; } ;;
    *)      [ "$NB23_LR" = 5e-3 ] && [ "$NB23_N_EPOCHS" = 2000 ] || { p1_die "$tag: trained arm needs lr 5e-3, 2000 epochs"; return 3; } ;;
  esac
  case $tag in
    *_so_*) [ "$AOIS" = southernoceanpac ] && [ "$DANIELS_RPICPOC_W" = 0 ] && [ "$POSI_W" = 0 ] \
              || { p1_die "$tag: SO single-AOI with Daniels/POSi off (zero SO coverage)"; return 3; } ;;
    *_na_*) [ "$AOIS" = natlsubpolar ] || { p1_die "$tag: AOIS=$AOIS"; return 3; } ;;
    *_eq_*) [ "$AOIS" = eqpac ] || { p1_die "$tag: AOIS=$AOIS"; return 3; } ;;
    *)      [ "$AOIS" = eqpac,natlsubpolar,southernoceanpac ] || { p1_die "$tag: AOIS=$AOIS"; return 3; } ;;
  esac
  case $tag in
    A3_*|A16_*) [ "$GLOBAL_SCALAR" = 1 ] || { p1_die "$tag: GLOBAL_SCALAR"; return 3; } ;;
    *)          [ "$GLOBAL_SCALAR" = 0 ] || { p1_die "$tag: GLOBAL_SCALAR"; return 3; } ;;
  esac
  case $tag in
    A14_*|A15_*|A16_*)
      [ "$DARWIN_PATTERN_W" = 0 ] && [ "$POC_SUB_W" = 0 ] && [ "$CHL1_W_EXTRA" = 0 ] \
        && [ "$NB23_PINN_WEIGHT" = 0 ] && [ "$DARWIN_IC" = 0 ] && [ "$MLD_CHANNEL" = 1 ] \
        && [ "$GEOTRACES_W" = 1 ] && [ "$GEOTRACES_SUB_W" = 1 ] \
        || { p1_die "$tag: observations-only config (section 5a) not in force"; return 3; } ;;
    A17_*|A21_*) [ "$DARWIN_PATTERN_W" = 0 ] && [ "$POC_SUB_W" = 0 ] && [ "$CHL1_W_EXTRA" = 0 ] \
             && [ "$NB23_PINN_WEIGHT" = 3 ] && [ "$DARWIN_IC" = 1 ] \
             || { p1_die "$tag: the three Darwin weights must be 0"; return 3; } ;;
    *) [ "$DARWIN_PATTERN_W" = 1 ] && [ "$DARWIN_IC" = 1 ] && [ "$MLD_CHANNEL" = 0 ] \
         || { p1_die "$tag: flagship Darwin block expected"; return 3; } ;;
  esac
  case $tag in
    A18_*|A19_*|A20_*|A21_*) [ "${TWIN_TARGET-}" = end ] && [ "${TWIN_ANCHORS-}" = 1 ] || { p1_die "$tag: twin settings"; return 3; } ;;
    *)     [ -z "${TWIN_TARGET+x}" ] && [ -z "${TWIN_ANCHORS+x}" ] || { p1_die "$tag: TWIN_* set"; return 3; } ;;
  esac
  case $tag in
    A4_*) [ "$DANIELS_RPICPOC_W" = 0 ] || { p1_die "$tag: anchor not off"; return 3; } ;;
  esac
  return 0
}

p1_diff_vs_a1() {  # keys differing from A1 must be exactly the keys this arm overrides
  local tag=$1 a1 me ov k diffkeys want
  a1=$( (p1_env A1_fs >/dev/null && p1_dump) ) || return 3
  me=$( (p1_env "$tag" >/dev/null && p1_dump) ) || return 3
  diffkeys=$(diff <(echo "$a1") <(echo "$me") | awk '/^>/{sub(/^> /,""); split($0,a,"="); print a[1]}' | sort -u | tr '\n' ' ')
  ov=$(p1_overrides "$tag") || return 3
  want=""
  for k in $ov; do
    k=${k%%=*}
    # an override that restates A1's value is not a difference
    if [ "$(echo "$a1" | grep "^$k=")" != "$(echo "$me" | grep "^$k=")" ]; then want="$want $k"; fi
  done
  want=$(echo "$want" | tr ' ' '\n' | grep -v '^$' | sort -u | tr '\n' ' ')
  echo "  $tag differs from A1 on: ${diffkeys:-<nothing>}"
  [ "$diffkeys" = "$want" ] || { p1_die "$tag: differs from A1 on [$diffkeys] but overrides [$want]"; return 3; }
}

# ---------------------------------------------------------------- data: staged ONCE, then verified
# Inputs copied into the tree (relative destination <- source), and inputs read in place.
P1_STAGED=(
  "data/daniels/Daniels_etal_2018_PANGAEA_888182.tab|$P1_SNAP/data/daniels/Daniels_etal_2018_PANGAEA_888182.tab"
  "scripts/darwin_ic_cache.npz|$P1_SNAP/scripts/darwin_ic_cache.npz"
  "scripts/darwin_ic_cache_natlsubpolar.npz|$P1_SNAP/scripts/darwin_ic_cache_natlsubpolar.npz"
  "scripts/darwin_ic_cache_southernoceanpac.npz|$P1_SNAP/scripts/darwin_ic_cache_southernoceanpac.npz"
)
P1_IN_PLACE=(
  "$HOME/dd_data/geotraces/GEOTRACES_IDP2025_Seawater.nc"
  "$HOME/dd_data/ecco_darwin_v5/cache/eqpac_targets_equatorial_pacific.pt"
  "$HOME/dd_data/ecco_darwin_v5/cache/eqpac_targets_north_atlantic_subpolar.pt"
  "$HOME/dd_data/ecco_darwin_v5/cache/eqpac_targets_southern_ocean_pacific.pt"
)
P1_MANIFEST_REL=data/P1_STAGE.md5

p1_stage_data() {  # ONE process, before any array is submitted (stage.sbatch). Never in a task.
  # Each copy goes to a temporary name in the destination directory and is renamed into place,
  # so no reader can ever see a partial file. An existing destination is never overwritten: it
  # must equal its source, else staging fails. The manifest (md5 of every staged and in-place
  # input) is itself written to a temporary name and renamed.
  local t=$1 e rel src dst tmp f
  for e in "${P1_STAGED[@]}"; do
    rel=${e%%|*}; src=${e#*|}; dst=$t/$rel
    [ -f "$src" ] || { p1_die "missing source $src"; return 3; }
    mkdir -p "$(dirname "$dst")" || return 3
    if [ -e "$dst" ]; then
      cmp -s "$src" "$dst" || { p1_die "$dst exists and differs from $src"; return 3; }
    else
      tmp=$dst.tmp.$$
      cp "$src" "$tmp" && cmp -s "$src" "$tmp" && mv -f "$tmp" "$dst" \
        || { rm -f "$tmp"; p1_die "staging $rel failed"; return 3; }
    fi
  done
  for f in "${P1_IN_PLACE[@]}"; do [ -f "$f" ] || { p1_die "missing input $f"; return 3; }; done
  tmp=$t/$P1_MANIFEST_REL.tmp.$$
  { for e in "${P1_STAGED[@]}"; do md5sum "$t/${e%%|*}"; done
    for f in "${P1_IN_PLACE[@]}"; do md5sum "$f"; done; } > "$tmp" \
    && mv -f "$tmp" "$t/$P1_MANIFEST_REL" || { rm -f "$tmp"; p1_die "manifest write failed"; return 3; }
  echo "[stage] $t: $(wc -l < "$t/$P1_MANIFEST_REL") inputs staged/recorded in $P1_MANIFEST_REL"
}

p1_verify_data() {  # every task: read-only md5 check against the manifest; never copies
  local t=$1 m
  m=$t/$P1_MANIFEST_REL
  [ -f "$m" ] || { p1_die "$t is not staged ($P1_MANIFEST_REL missing): run stage.sbatch first"; return 3; }
  [ "$(wc -l < "$m")" -eq $(( ${#P1_STAGED[@]} + ${#P1_IN_PLACE[@]} )) ] \
    || { p1_die "manifest $m has the wrong number of entries"; return 3; }
  md5sum --quiet -c "$m" || { p1_die "staged inputs do not match $m"; return 3; }
  # The manifest must also carry the md5s fixed before any Job A data existed (prereg section 3).
  local sum name
  while read -r sum name; do
    awk -v s="$sum" -v n="$name" '$1 == s && $2 ~ ("/" n "$") { ok = 1 } END { exit !ok }' "$m" \
      || { p1_die "input $name does not have its pre-registered md5 $sum"; return 3; }
  done < "$P1_TREE/scripts/slurm/paper1_jobA/inputs.md5"
}

# ---------------------------------------------------------------- one chunk, with its marker
p1_mark() {  # p1_mark ROOT TAG CHUNK STATUS [NOTE]: atomic per-chunk status, first word OK|FAIL
  local f=$1/markers/${2}_c$3.status
  mkdir -p "$1/markers" || return 3
  printf '%s %s job=%s task=%s map=%s smoke=%s %s %s\n' "$4" "$(cat "$P1_TREE/GIT_SHA")" \
    "${SLURM_ARRAY_JOB_ID:-${SLURM_JOB_ID:-none}}" "${SLURM_ARRAY_TASK_ID:-none}" "$P1_GROWTH_MAP" \
    "${P1_SMOKE:-0}" "$(date -u +%FT%T)" "${5:-}" > "$f.tmp.$$" && mv -f "$f.tmp.$$" "$f"
}

p1_markers_ok() {  # p1_markers_ok ROOT TAG NCHUNK: 0 iff every chunk's marker is OK from this tree
  local c first sha
  sha=$(cat "$P1_TREE/GIT_SHA")
  for (( c = 0; c < $3; c++ )); do
    read -r -a first < "$1/markers/${2}_c$c.status" 2>/dev/null || { echo "  chunk $c: no marker"; return 1; }
    [ "${first[0]-}" = OK ] && [ "${first[1]-}" = "$sha" ] \
      || { echo "  chunk $c: marker '${first[*]-}'"; return 1; }
  done
}

p1_run_chunk() {  # p1_run_chunk TAG CHUNK ROOT [SEEDS]: build, assert, run, check, mark
  # Writes ROOT/TAG/*.json and ROOT/markers/TAG_cCHUNK.status. The marker is FAIL from the start
  # and becomes OK only after the runner exited 0 AND the artifact check passed. The grader
  # refuses an arm unless every chunk is OK from the same tree (p1_markers_ok, paper1_verdicts).
  # P1_SMOKE=1 (CPU smoke only): after the arm is asserted as declared, lr 0 / 1 epoch.
  local tag=$1 k=$2 root=$3 seeds=${4:-} rc
  [ -n "$seeds" ] || seeds=$(seq -s, $(( k * 10 )) $(( k * 10 + 9 )))
  p1_mark "$root" "$tag" "$k" FAIL "started, not finished" || return 3
  p1_env "$tag" || { p1_mark "$root" "$tag" "$k" FAIL "p1_env"; return 3; }
  p1_assert "$tag" || { p1_mark "$root" "$tag" "$k" FAIL "p1_assert"; return 3; }
  p1_diff_vs_a1 "$tag" || { p1_mark "$root" "$tag" "$k" FAIL "p1_diff_vs_a1"; return 3; }
  if [ "${P1_SMOKE:-0}" = 1 ]; then export NB23_LR=0 NB23_N_EPOCHS=1; fi
  export NB23_SEEDS=$seeds OUTPUT_DIR=$root/$tag
  mkdir -p "$OUTPUT_DIR"
  echo "[prov] host=$(hostname) tree=$(cat "$P1_TREE/GIT_SHA") map=$P1_GROWTH_MAP smoke=${P1_SMOKE:-0} pco2_atm_uatm=${PCO2_ATM_UATM:-0} runner_md5=$(md5sum "$P1_TREE/scripts/run_v3.0_joint_multi_aoi.py" | cut -d' ' -f1) box_md5=$(md5sum "$P1_TREE/src/darwindiff/carroll6_5pft_2layer.py" | cut -d' ' -f1) registry_md5=$(md5sum "$P1_TREE/src/darwindiff/carroll6.py" | cut -d' ' -f1) config_md5=$(md5sum "$P1_CFG" | cut -d' ' -f1) arms_md5=$(md5sum "$P1_ARMS_TSV" | cut -d' ' -f1)"
  echo "[start] $(date -u +%F_%T) tag=$tag chunk=$k seeds=$NB23_SEEDS overrides='$(p1_overrides "$tag")'"
  echo "[effective config]"; p1_dump | sed 's/^/  /'
  python -u "$P1_TREE/scripts/run_v3.0_joint_multi_aoi.py"
  rc=$?
  echo "=== runner rc=$rc $(date -u +%F_%T) tag=$tag ==="
  [ "$rc" -eq 0 ] || { p1_mark "$root" "$tag" "$k" FAIL "runner rc=$rc"; return "$rc"; }
  p1_artifact_check "$OUTPUT_DIR" "$NB23_SEEDS"
  rc=$?
  if [ "$rc" -eq 0 ]; then p1_mark "$root" "$tag" "$k" OK "artifact check passed"
  else p1_mark "$root" "$tag" "$k" FAIL "artifact check rc=$rc"; fi
  return "$rc"
}

p1_artifact_check() {  # the artifacts must RECORD the configuration the environment asked for
  python - "$1" "$2" <<'PY'
import glob, json, math, os, sys
out, seeds = sys.argv[1], [int(s) for s in sys.argv[2].split(",")]
E = os.environ
want = {
    "growth_as_times": E["GROWTH_AS_TIMES"] == "1",
    "dt_days": float(E.get("DT_DAYS", "0.25")),
    "n_steps": int(E["N_STEPS"]),
    "n_epochs": int(E["NB23_N_EPOCHS"]),
    "lr": float(E["NB23_LR"]),
    "global_scalar": E["GLOBAL_SCALAR"] == "1",
    "aois": E["AOIS"].split(","),
    "use_darwin_ic": E["DARWIN_IC"] == "1",
    "use_mld_channel": E["MLD_CHANNEL"] == "1",
    "darwin_pattern_w": float(E["DARWIN_PATTERN_W"]),
    "daniels_rpicpoc_w": float(E["DANIELS_RPICPOC_W"]),
    "posi_w": float(E["POSI_W"]),
    "pinn_w": float(E["NB23_PINN_WEIGHT"]),
    "pinn_dfe1_exact": E.get("PINN_DFE1_EXACT", "0") == "1",
    "fixed_pft_rates_legacy": False,
    "twin_noise": float(E.get("TWIN_NOISE", "0")),
    "twin_anchors": E.get("TWIN_ANCHORS", "0") == "1",
    "poc_sub_w": float(E["POC_SUB_W"]),
    "chl1_w_extra": float(E["CHL1_W_EXTRA"]),
    "twin_target": E.get("TWIN_TARGET", "off"),
    "param_log_scale": E.get("PARAM_LOG_SCALE", ""),
    "pco2_atm_uatm": E.get("PCO2_ATM_UATM", "0") == "1",
}
growth = ([0.2, 10.0] if E["GROWTH_AS_TIMES"] == "1" else [0.1, 2.0])
bad = []
for s in seeds:
    fs = glob.glob(os.path.join(out, f"*_seed{s}_*.json"))
    if len(fs) != 1:
        bad.append(f"seed {s}: {len(fs)} artifacts"); continue
    d = json.load(open(fs[0]))
    for k, v in want.items():
        if d.get(k) != v:
            bad.append(f"seed {s}: {k}={d.get(k)!r}, expected {v!r}")
    for g in ("Smallgrow", "Biggrow"):
        if d.get("param_bounds", {}).get(g) != growth:
            bad.append(f"seed {s}: param_bounds[{g}]={d.get('param_bounds', {}).get(g)}")
    cc = d.get("clamp_counter") or {}
    if not cc.get("enabled") or set(cc.get("per_aoi", {})) != set(want["aois"]):
        bad.append(f"seed {s}: clamp_counter missing or incomplete")
    for p, pv in (d.get("params") or {}).items():
        for key in ("per_aoi_recovered", "per_aoi_recovered_geom", "per_aoi_recovered_median"):
            if set(pv.get(key) or {}) != set(want["aois"]):
                bad.append(f"seed {s}: {p}.{key} missing or AOIs differ")
    # The pCO2 the box saw, per AOI: micro-atm (200-600) when the switch is on, atm (< 0.01) when off.
    rng = d.get("pco2_atm_range_per_aoi") or {}
    for a in want["aois"]:
        r = rng.get(a)
        if not (isinstance(r, list) and len(r) == 2 and all(isinstance(x, (int, float)) and math.isfinite(x) for x in r)):
            bad.append(f"seed {s}: pco2_atm_range_per_aoi[{a}]={r!r}"); continue
        ok = (200.0 <= r[0] <= r[1] <= 600.0) if want["pco2_atm_uatm"] else (r[1] < 0.01)
        if not ok:
            bad.append(f"seed {s}: pco2 range {a} {r} does not match pco2_atm_uatm={want['pco2_atm_uatm']}")
print("[artifact check] " + ("OK: recorded config matches the environment for "
                             f"{len(seeds)} seeds" if not bad else "FAIL"))
for b in bad:
    print("  " + b)
sys.exit(4 if bad else 0)
PY
}
