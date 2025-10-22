breed [refugees-households refugees-household]
breed [households household]
breed [propertys property]

globals
[
  GDP ; Control economy GDP based on initial GDP and updated random percentage change
  inflation-val ; Control economy inflation based on initial inflation, current GDP and updated random percentage change
  total-households-count ;track total number of household count for plotting purposes
  total-population ;track total population for plotting purposes
  total-residential-count ;track total number of residential properties for plotting purposes
  total-slum-count ;track total number of slum properties for plotting purposes
  total-occupied-count ;track total number of occupied properties for plotting purposes
  total-available-count ;track total number of available properties for plotting purposes
  central-prop-val ; property value in central area to randomise from
  outer-prop-val; property value in outer area to randomise from
  central-prop-num ; property count in central area to be randmoised from
  min-central-prop-num ; mimimum property count in central area to be added to the random value above
  outer-prop-num ; property count in outer area to be randmoised from
  min-outer-prop-num; mimimum property count in outer area to be added to the random value above
  max-central-propoerty-percent ;maximum capacity percentage of central patches of properties
  max-outer-propoerty-percent ;maximum capacity percentage of outer patches of properties
  max-outer-propoerty-count; maximum capacity of outer patches that are empty of properties
  central-rent-percent; rent percentage of property value for central areas
  central-rent-percent-min ; minimum rent percentage of central areas to be added to the value above
  outer-rent-percent ; rent percentage of property value for outer areas
  outer-rent-percent-min ; minimum rent percentage of outer areas to be added to the value above
  central-income-percent ;percentage of extra income on top of expenses and rent for central areas to be randmoised from
  central-income-percent-min ;minimum percentage of extra income on top of expenses and rent for central areas to be added to the value above
  outer-income-percent ;percentage of extra income on top of expenses and rent for outer areas to be randmoised from
  outer-income-percent-min ;minimum percentage of extra income on top of expenses and rent for outer areas to be added to the value above
  resident-savings ;resident savings value to be randomised (max value)
  refugees-savings ; refugees savings value to be randomised (max value)
  kick-out-threshold ;kick out decision threshold to decide whether household will use their savings when cannot afford current property or search for cheaper option
  update-econ-ticks ;how many ticks to wait before updating the economy.
  gdp-percent ;percentage to change dgp every tick to randmoise from
  inflation-percent ;percentage to change inflation every tick to randmoise from
  min-gdp-percent ;minimum percentage to change dgp every tick to be added to previous value
  min-inflation-percent ;minimum percentage to change inflation every tick to be added to previous value
  min-maintain-level ; lowest maintain value a property can reach
  refugees-shock-update-rent-percent ; refugees max impact on properties values and rent to be randmoised from
  slum-max-maintain-level ; maintanance level of properties to be considered as slums
  slum-percent-min ;percentage of slums properties within patches to be considered as slum
  occupied-rate-min ;minimum occupied rate for a patch properties to be considered as slum
  regeneration-ticks ;interval of applying regeneration
  refugees-expenses-income-percent ;percentage of extra income on top of expenses for refugees to be randmoised from
  maintain-level-update ; the update of maintaince level that will occur at every tick
  rent-percent-update ; the percentage of property rent update that happens at every tick
  value-percent-update ; the percentage of property value update that happens at every tick

  ;adding variables for plots
  average-rent-central ;average rent of properties in central areas
  average-rent-outer ;average rent of properties in outer areas
  average-val-central ;average value of properties in central areas
  average-val-outer ;average value of properties in outer areas
  average-rent-slum-central ;average rent of slum properties in central areas
  average-rent-slum-outer ;average rent of slum properties in outer areas
  average-val-slum-central ;average val of slum properties in central areas
  average-val-slum-outer ;average val of slum properties in outer areas
  resident-searching-count ;resident counts that are in searching for property state
  refugees-searching-count ;refugees counts that are in searching for property state
]

patches-own
[population-count ;total population in a patch
  num-household ; represents the number of houshould in each patch
  avg-value ;average value of properties in the patch
  central? ;a boolean variable to determine if the patch is central or not
  occupied-resedintal ;number of occupied resedintal properties
  available-resedintal ;number of available resedintal properties
  num-properties ; number of properties in a patch
  wet-land? ;a boolean variable to identify if the patch has a land wet condition
  unsuitable-for-construction? ; a boolean to identify if the patch is unsuitable for construction
  propertys-locations ;list of locations of properties within the patch
  household-locations ;list of locations of households within the patch
  random-boolean ; random variable that determine whether the batch is unstable for having properties or not (based on wet-land? and unsuitable-for-construction?)
  max-propoerty-count ; max number of properties can be built on a patch
  avg-maintain ;average maintainance level in the patch based on its properties
  avg-population ;average population of the patch
  occupied-rate ;rate of occupied properties within a patch
  patch-slum? ; a boolean to show whether a patch is slum or not
]

propertys-own [
  maintain-level ;property maintaince level
  value ; property value
  rent ; property rent
  slum? ; a boolean to show whether a property is slum or not
  occupied? ; a boolean to show whether a property is occupied or not.
]

households-own
[
  income ; based on the lowest and highest avarage salary world wide
  search? ;a boolean to identify if the household is searching for a new property
  num-members ;represent the number of family memebers in each household
  expenses ;based on the lowest and highest avarage cost of living world wide
  site-long ; a variable to track how long the households spent in the current property
  payable-rent ;based on the lowest and highest avarage rent world wide
  current-property ; a link to the property the household occupy
  savings ; the savings a household has which is generate as a random value
  search-long ; a variable to track how long the household has been searching for a property
]

refugees-households-own
[
  income ;based on the UN estimate of average refugees income worldwide
  search? ;a boolean to identify if the refugees household is searching for a new property
  expenses ;based on the lowest and highest avarage cost of living world wide
  payable-rent ;based on the lowest and highest avarage rent world wide
  refugees-num-members ;represent the number of family memebers in each refugees household
  current-property ; a link to the property the refugees household occupy
  site-long ; a variable to track how long the refugees households spent in the current property
  savings ; the savings a refugees household has which is generate as a random value
  search-long ; a variable to track how long the refugees household has been searching for a property
]

to setup
  clear-all
  reset-ticks
  set GDP initial-GDP ; inintialise the GDP with the input initial GDP from slider
  set inflation-val initial-inflation ; inintialise inflation with the input initial inflation from slider
  setup-global-variable ; initialise global variables
  patch-setup ;setup patches based on distributing them in central vs outer with randomly selected cells as unsuitable
  identify-inappropriate-land ;update patches colors in red as central, blue as outer and green as unsuitable
  create-properties-on-patches ;create properties and households on patches and calculate patches average values
  identify-inappropriate-land ;update patches colors in red as central, blue as outer and green as unsuitable after updating average value
  calc-overall-population ;calculating overall initial population after setup
  calc-overall-properties ;calculating overall initial properties after setup
end

to go
  tick
  if Regeneration [gov-regeneration 0.15] ;regeneration of slums patches in case their average maintainance level goes below 0.15
  kick-out households ;apply kick out household function on normal households
  kick-out refugees-households ;apply kick out household function on refugees households
  search 6 0.5 0.2 0.3 ; running search function by defining search months as 6, residential cost as 50% of patch average property value, slum cost as 20% of patch average property value and 30% of max capacity above patch capacity for slum creation
  search-refugees 10 0.5 0.2 0.3 ; running search function by defining search months as 10, residential cost as 50% of patch average property value, slum cost as 20% of patch average property value and 30% of max capacity above patch capacity for slum creation
  update-savings ; update savings of all households including refugees by taking into account their cost of building slums or properties
  update-economy ; update economy based on changing GDP and inflation
  update-patchs ;update patches avg-maintain, avg-value, total population
  simulate-refugees-shocks refugees-shock-count + 1 ;simulating a refugees shock by splitting the total added refugees into several shocks defined as input
  update-maintain-level ;update maintain level for all properties every month
  convert-to-slum 0.2 ; convert to slum all properties that fall below 0.2 in their maintaince level
  calc-overall-properties ;calculating overall initial properties after setup
  calc-average-house-val ;calculating average house value for slums and normal properties for central and outer areas
  calc-searching-count ;calculating number of normal and refugees households are searching for properties.
end

to setup-global-variable
  set central-prop-val 1100000
  set outer-prop-val 225000
  set central-prop-num 5
  set min-central-prop-num 5
  set outer-prop-num 5
  set min-outer-prop-num 0
  set max-central-propoerty-percent 1.3
  set max-outer-propoerty-percent 1.5
  set max-outer-propoerty-count 5
  set central-rent-percent 0.025
  set central-rent-percent-min 0.05
  set outer-rent-percent 0.025
  set outer-rent-percent-min 0.025
  set central-income-percent 0.2
  set central-income-percent-min 0.1
  set outer-income-percent 0.2
  set outer-income-percent-min 0.1
  set resident-savings 150000
  set refugees-savings 100000
  set kick-out-threshold 0.5
  set update-econ-ticks 6
  set regeneration-ticks 3
  set gdp-percent 0.1
  set min-gdp-percent 0.05
  set inflation-percent 0.04
  set min-inflation-percent 0.02
  set min-maintain-level 0.1
  set refugees-shock-update-rent-percent 0.4
  set slum-max-maintain-level 0.3
  set slum-percent-min 0.5
  set occupied-rate-min 0.8
  set refugees-expenses-income-percent 0.6
  set maintain-level-update 0.002
  set rent-percent-update 0.005
  set value-percent-update 0.005
end

to patch-setup  ;setting-up pstches initial state
   ask patches [
    set avg-maintain 1 ;patches with no properties or not occupied and with no population and are not slum (which are all set to 0 or false here) have a avg-maintan of 1 which is the highst.
    set avg-population 0
    set occupied-rate 0
    set patch-slum? False
    set wet-land? False
    set unsuitable-for-construction? False
    set random-boolean random-float 1
   ifelse ((pxcor >= max-pxcor * -1 * central-area and pxcor <= max-pxcor * central-area) and (pycor >= max-pycor * -1 * central-area and pycor <= max-pycor * central-area)) [
      set central? true ;setting the vcentral area of the city in the middle of the patches
      set random-boolean -100
    ] [
      set central? false
      if (random-boolean <= (wet-land-percent / 100)) ; sitting wet-land? to identify inapproperiate land
      [
        set wet-land? True
      ]
      if (random-boolean >= ((100 - unsuitable-for-construction-percent)/ 100)) ;sitting unsuitable-for-construction? to identify inapproperiate land
      [
        set unsuitable-for-construction? True
      ]
  ]
  ]
end

to refugees-setup [shock-percent]
  create-refugees-households refugees-shock / 100 * shock-percent * total-households-count [
  set color brown ;setting refugees color to different color than households
  setxy random-pxcor random-pycor ;setting their location when they enter to random
  set size 0.6
  set refugees-num-members random 5 + 1 ; setting the number of members of refugees household
  set income refugees-income-per-person * refugees-num-members ; refugees income is set by numbers from UN which is the amount of money they give per person in this model this amount can be adjusted using the slider.
  set search? True ; the initail situation for refugees when they enter is to search for properties as they don't have it assigend.
  set expenses income * refugees-expenses-income-percent  ; the expenses of refugees is 60% from their income
  set payable-rent 0 ;they don't have as they are still searching
  set current-property 0 ;they don't have property
  set site-long 0 ;beacuse they have just entered and searching and they don't have any property.
  set search-long 0 ; because they have just started searching
  set savings random refugees-savings
  ]

end

to identify-inappropriate-land
  ask patches [
  ifelse central?
  [set pcolor scale-color red ((avg-value / 10000) + 10) 0 100] ;setting the color of cental areas to red
  [ifelse (wet-land? or unsuitable-for-construction?) ;setting the color of inaproperiat land to green
    [set pcolor green ]
     [set pcolor scale-color blue ((avg-value / 10000) + 10) 0 100] ;setting color for the outer area to blue
  ]]
end

to calc-patch-avg-value
  set avg-value 0
  set avg-maintain 0

  ifelse num-properties > 0
  [
  ask propertys-here[
    set avg-value avg-value + value
    set avg-maintain avg-maintain + maintain-level
  ]
    set avg-value avg-value / num-properties
    set avg-maintain avg-maintain / num-properties
    set avg-population population-count / num-properties
    set occupied-rate occupied-resedintal / num-properties
  ]
  [
    set avg-value 0
    set occupied-rate 0
    set avg-population 0
    set avg-maintain 1
  ]
end

to create-properties-on-patches
  ask patches [
    set population-count 0
    ifelse central?
    [
      set num-properties random central-prop-num + min-central-prop-num  ; Random number of properties per patch
      set max-propoerty-count num-properties * max-central-propoerty-percent ; Max property number in a patch
      let rent-percent random central-rent-percent + central-rent-percent-min ;setting rent percent for central areas to random percent between 2.5% and 7.5%
      let income-percent random-float central-income-percent + central-income-percent-min ;people with central areas have more income
      let expenses-val cost-of-living * (1.1 + random-float 0.05) ;setting the expenses to be the cost of living * random number between 1.1 to 1.15 as the cost of living in central areas in higher.
      set occupied-resedintal (num-properties * central-property-occupied-rate / 100) ;
      set num-household occupied-resedintal
      set available-resedintal (num-properties - occupied-resedintal)
      let prop-val central-prop-val * (0.7 + random-float 0.6) ;where the value of property in central areas is higher than outer areas
      create-properties occupied-resedintal prop-val rent-percent income-percent expenses-val
      create-properties available-resedintal prop-val rent-percent 0 0
    ]
    [ifelse pcolor != green
    [
    set num-properties random outer-prop-num + min-outer-prop-num  ; Random number of properties per patch
    set max-propoerty-count num-properties * max-outer-propoerty-percent ; setting the outer area capacity of properties

    if (num-properties <= 2) ; Reduce probability of properties in the outer side of the city
        [
          set num-properties 0
          set max-propoerty-count max-outer-propoerty-count
        ]
        let rent-percent random outer-rent-percent + outer-rent-percent-min ; for the outer areas which is a random number of 2.5% and 5.5%
        let income-percent random-float outer-income-percent + outer-income-percent-min ;between 10% and 30%
        let expenses-val cost-of-living ;in outer areas is equal to the cost of living and is not as expensive as in central
        set occupied-resedintal (num-properties * outer-property-occupied-rate / 100)
        set num-household occupied-resedintal
        set available-resedintal (num-properties - occupied-resedintal)
        let prop-val outer-prop-val * (0.8 + random-float 0.4)
        create-properties occupied-resedintal prop-val rent-percent income-percent expenses-val
        create-properties available-resedintal prop-val rent-percent 0 0
    ]
      [set max-propoerty-count max-outer-propoerty-count]
    ]
    calc-patch-avg-value
  ]
end

to create-properties [num-properties-val prop-val rent-percent income-percent expenses-val]
  set propertys-locations n-values num-properties-val [n -> random-float 1]  ; Random locations within the patch
    foreach propertys-locations [
    let this-property 0
      sprout-propertys 1 [
        set size 0.4
        set shape "house" ;settingh properties shape to be a house to be better visualised
        set color pink  ;Set color of properties
      set value prop-val
      set maintain-level (1 - random-float 0.3)
      set rent prop-val * rent-percent / 12 ;rent is considered the monthly rent based on a percentage of property value
      set slum? False
      set this-property self
      set occupied? False
      ]
    if (income-percent > 0)
      [sprout-households 1 [ ;setting up households for initialisation
        set size 0.6
        set color white ;Set color of households
        set num-members random 5 + 1 ;setting households member number to be a number between 1-5
        set savings random resident-savings ;at the initialisation households have their own saving that they might use it later
        set expenses expenses-val * num-members ; households expenses is related to households member number
        set population-count population-count + num-members
        set payable-rent [rent] of this-property ; setting the rent that they will pay for the property based on the current occupied rent
        set current-property this-property
        set site-long 0
        let budget (payable-rent + expenses)
        set income (budget * (1 + income-percent))
        set search? False
        set search-long 0
        ask current-property [
          set occupied? True
        ]
        set population-count population-count + num-members
      ]
      ]
      ]
end


to kick-out [residents]
  ask residents [
  let household-budget (income - expenses)
  let kick-out-decision-prop 0
  if household-budget < payable-rent ;Every month, if household-budget < payable-rent then kick-out logic will be evaluated
  [
      if (household-budget + savings >= payable-rent) ;if this is true then hiuseholds will have the option to use saving for rent based on random value otherwise if it is false he will household will be kikcked out
      [
        set kick-out-decision-prop random-float 1 ;selecting a value between 0 and 1 as leaving decision
      ]
      ifelse ( kick-out-decision-prop <= kick-out-threshold) ;leave if decision random value below or equal 0.5
      [set search? True
      set payable-rent 0
      ask current-property [
          set occupied? False
        ]
      set current-property 0
      set search-long 0
      ask patch-here
        [
          set occupied-resedintal occupied-resedintal - 1
          set available-resedintal available-resedintal + 1
        ]
      ]
      [
        set savings (savings + household-budget - payable-rent) ;stay and use saving if decision random value above 0.5
      ]
  ]]
end


to search [max-search-long residnetial-percent-cost slum-percent-cost slum-percent-count]
  ask households[
  if (search?)
  [ let household-budget (income - expenses)
    let affordable-properties other propertys-here with [(rent <= household-budget) and not occupied?] ;Every month, households searching check all properties at current patch. In case of affordable property (rent <= household-budget) they will rent it.
    set site-long 0
    ifelse any? affordable-properties [
      let new-property one-of affordable-properties
      set payable-rent [rent] of new-property
      set current-property new-property
      set search? False
      ask current-property [
          set occupied? True
        ]
      ask patch-here
        [
          set occupied-resedintal occupied-resedintal + 1
          set available-resedintal available-resedintal - 1
        ]
    ]
        [ ;Otherwise, they keep searching for number of months (6 for residents).
        right (random 181) - 90
        forward 1
        set search-long search-long + 1
        ]
      if (search-long > max-search-long)[
        let avg-val-patch 0
        let suitable? True
        let can-build? True
        let can-build-slum? True
        if (policy-enforcement-level = "High")
        [set can-build-slum? False]
        ask patch-here
        [
          ifelse (avg-value > 0)
          [set avg-val-patch avg-value]
          [set avg-val-patch outer-prop-val]
          if pcolor = green
          [
            set suitable? False
          ]
          if num-properties >= max-propoerty-count ;if no capacity, household won’t be able to build properties.
          [set can-build? False]
          if num-properties >= (max-propoerty-count * slum-percent-count) ;if no capacity, household can still build sluns up to 30% more of the patch capacity
          [set can-build-slum? False]

        ]
      ifelse ((savings >= residnetial-percent-cost * avg-val-patch) and suitable? and can-build?)  ;If household savings >= cost percentage * average property value, then build a property
        [
          build-property-residential avg-val-patch yellow residnetial-percent-cost]
        [
          if (can-build-slum? and ((policy-enforcement-level = "Medium") and suitable?) or (policy-enforcement-level = "Low")) ;if policy is not high, household will build slum costing small percentage of patch average property value (savings can be negative). Or if not suitable for build and if policy is on low, household will also build slum as before
          [build-property-slum avg-val-patch sky slum-percent-cost]
        ]
  ]
  ]
  ]
end

to search-refugees [max-search-long residnetial-percent-cost slum-percent-cost slum-percent-count]
  ask refugees-households[
  if (search?)
  [ let household-budget (income - expenses)
    let affordable-properties other propertys-here with [(rent <= household-budget) and not occupied?] ;Every month, refugees-household searching check all properties at current patch. In case of affordable property (rent <= household-budget) they will rent it.
    set site-long 0
    ifelse any? affordable-properties [
      let new-property one-of affordable-properties
      set payable-rent [rent] of new-property
      set current-property new-property
      set search? False
      ask current-property [
            set occupied? True
        ]
      ask patch-here
        [
          set occupied-resedintal occupied-resedintal + 1
          set available-resedintal available-resedintal - 1
        ]
    ]
        [;Otherwise, they keep searching for number of months (10 for refugees).
        right (random 181) - 90
        forward 1
        set search-long search-long + 1
        ]
      if (search-long > max-search-long)[
        let avg-val-patch 0
        let suitable? True
        let can-build? True
        let can-build-slum? True
        if (policy-enforcement-level = "High")
        [set can-build-slum? False]
        ask patch-here
        [
          ifelse (avg-value > 0)
          [set avg-val-patch avg-value]
          [set avg-val-patch outer-prop-val]
          if pcolor = green
          [
            set suitable? False
          ]
          if num-properties >= max-propoerty-count  ;if no capacity, refugees-households won’t be able to build properties.
          [set can-build? False]
          if num-properties >= (max-propoerty-count * slum-percent-count)  ;if no capacity, refugees-households can still build sluns up to 30% more of the patch capacity
          [set can-build-slum? False]
        ]
      ifelse ((savings >= residnetial-percent-cost * avg-val-patch) and suitable? and can-build?) ;If household savings >= cost percentage * average property value, then build a property
        [build-property-residential avg-val-patch yellow residnetial-percent-cost]
        [
          if (can-build-slum? and ((policy-enforcement-level = "Medium") and suitable?) or (policy-enforcement-level = "Low")) ;if policy is not high, refugges-households will build slum costing small percentage of patch average property value (savings can be negative). Or if not suitable for build and if policy is on low, refugees-household will also build slum as before
          [build-property-slum avg-val-patch sky slum-percent-cost]
        ]
  ]
  ]
  ]
end

to update-income [income-percent]
    set income (income + (income * income-percent))
end

to update-rent [rent-percent]
    set value (value * (1 + rent-percent))
    set rent (rent * (1 + rent-percent))
end

to update-savings
  ask households [
    if not search?
    [
      set savings savings + income - expenses - payable-rent
      set site-long site-long + 1
    ]
  ]
end

to update-economy
  if ticks mod update-econ-ticks = 0 [
    let change-percentage random-float gdp-percent - min-gdp-percent  ; Generate a random percentage change between -10% and 10%
    let inflation-percentage random-float inflation-percent - min-inflation-percent
    set GDP GDP * (1 + change-percentage)  ; Calculate the change in GDP based on the percentage and Update the GDP based on the calculated change
    set inflation-val inflation-val * (1 + (change-percentage + inflation-percentage))
    ask propertys[update-rent (change-percentage + inflation-percentage)]
    ask households[
      update-income change-percentage
      if (current-property != 0) [
      set payable-rent [rent] of current-property
      set expenses expenses * (1 + (change-percentage + inflation-percentage))
      ]
    ]
  ]
end

to update-patchs
  ask patches[
    set avg-maintain 0
    set population-count 0
    ask households-here[
      if (current-property != 0)
      [set population-count population-count + num-members]
    ]
    ask propertys-here[
      set avg-maintain avg-maintain + maintain-level
    ]
    ifelse (num-properties > 0)
    [
      set avg-maintain avg-maintain / num-properties
      set avg-population population-count / num-properties
      set occupied-rate occupied-resedintal / num-properties
    ]
    [
      set avg-maintain 1
      set avg-population 0
      set occupied-rate 0
    ]
  ]
end

to update-maintain-level
  ask propertys[
    if (maintain-level > min-maintain-level)
    [set maintain-level maintain-level - maintain-level-update]
    set rent rent * (1 - rent-percent-update)
    set value value * (1 - value-percent-update)
  ]
end


to add-refugees-shock
  ask propertys [
    update-rent random-float refugees-shock-update-rent-percent ;When refugees are added, this causes properties values and rents to increase by a random percentage of a defined threshold of 40%
  ]
  ask households [
    if (current-property != 0)[
      set payable-rent [rent] of current-property]
  ]
end

to simulate-refugees-shocks [shock-count]
  let ticks-list n-values shock-count [n -> n * 15]
  if member? ticks ticks-list[
    add-refugees-shock
    refugees-setup (1 / shock-count)
  ]
end


to build-property [patch-avg-value prop-color percent-cost percent-val max-maintain-level slum-val]
  let this-property 0
  let this-property-val 0
    ask patch-here
    [
      sprout-propertys 1 [
        set size 0.5
        set shape "house"
        set color prop-color
        set value patch-avg-value * percent-val * (0.8 + random-float 0.4) ;make value of property based on instered value and with variation between 80% and 120%
      set maintain-level (max-maintain-level - random-float 0.1) ;maintain level will be high randomised between 0.9 and 1
      set rent 0
      set this-property-val value
      set slum? slum-val
      set this-property self
      set occupied? True
  ]
    if(not slum-val)
    [set occupied-resedintal occupied-resedintal + 1
      set num-properties num-properties + 1]
  ]
  set savings savings - (this-property-val * percent-cost) ;savings of houshold will be reduced by the property cost of building
  set current-property this-property
  set search? False
  set site-long 0
end

to build-property-residential [patch-avg-value prop-color percent-cost]
  build-property patch-avg-value prop-color percent-cost 1 1 False ;building residential property with slum as false and, max maintain level as 1, value is at 100% of average patch property value while cost is around 50% of value
end

to build-property-slum [patch-avg-value prop-color percent-cost]
  let outer-patch? True
  ask patch-here [
    if central? [set outer-patch? False]] ; slums cannot be created on central location, only existing building can be turned to slums
  if outer-patch?
  [build-property patch-avg-value prop-color percent-cost percent-cost slum-max-maintain-level True] ; building slum property with slum as true and, max maintain level as 0.3, value is at 20% of average patch property value while cost is around 20% of value
end




to convert-to-slum [maintain-slum-level]
  ask propertys[
    if (maintain-level <= maintain-slum-level) ;Properties convert to slums in case their maintenance level fall below defined threshold.
    [set slum? True
    set color sky]
  ]

  identify-inappropriate-land

  ask patches[
    let slum-percent 0
    ask propertys-here[
      if slum? [set slum-percent slum-percent + 1]
    ]
    ifelse (max-propoerty-count > 0)
    [set slum-percent slum-percent / max-propoerty-count]
    [set slum-percent 0]

    if ((avg-maintain <= slum-max-maintain-level) and (slum-percent >= slum-percent-min) and (occupied-rate >= occupied-rate-min)) ;patches will be converted to slums if average maintenance levels fall below defined threshold (0.4), percentage of patch properties capacity as slum is above defined threshold (50%) and occupied rate is above defined threshold (80%).
    [
      set patch-slum? True
      set pcolor violet
    ]
    ]
end


to patch-regeneration [min-patch-param]
  ask min-patch-param
      [
        set pcolor orange
        set patch-slum? False
        ifelse central? ;Patch is suitable for building; properties are regenerated, and their value and rent increases (leaving existing occupier on old rents)
        [
          set avg-maintain 0
          ask propertys-here
          [
            set color pink
            set slum? False
            set maintain-level (1 - random-float 0.1)
            set avg-maintain avg-maintain + maintain-level
            let rent-percent random central-rent-percent + central-rent-percent-min
            set value central-prop-val * (0.7 + random-float 0.6)
            set rent (value * rent-percent / 12)
          ]
          set avg-maintain avg-maintain / num-properties
        ]
        [
          ifelse ((not wet-land?) and (not unsuitable-for-construction?)) ;Patch is suitable for building; properties are regenerated, and their value and rent increases (leaving existing occupier on old rents)
          [
              ask propertys-here
              [
                set color pink
                set slum? False
                set maintain-level (1 - random-float 0.1)
                set avg-maintain avg-maintain + maintain-level
                let rent-percent random outer-rent-percent + outer-rent-percent-min
                set value outer-prop-val * (0.8 + random-float 0.4)
                set rent value * rent-percent / 12
              ]
            set avg-maintain avg-maintain / num-properties
          ]
          [
            ask households-here ;Patch is not suitable for building; properties are removed, and household are kicked out to find another property.
            [
              set search? True
              set payable-rent 0
              set current-property 0
              right (random 181) - 90
              forward 1
              set search-long 0
            ]
            ask refugees-households-here ;refugees-household are kicked
            [
              set search? True
              set payable-rent 0
              set current-property 0
              right (random 181) - 90
              forward 1
              set search-long 0
            ]
            ask propertys-here ;properties are removed
            [die]
          set num-properties 0
          set occupied-resedintal 0
          set occupied-rate 0
          set available-resedintal 0
          set population-count 0
          set avg-population 0
          set avg-maintain 1
          ]
        ]
        set pcolor orange
      ]
end

to gov-regeneration [min-regen-value]
  if ticks mod regeneration-ticks = 0 [ ;Every 3 months, the patch with least average maintenance value identified (prioritise central over outer areas).
      let slum-patches patches with [patch-slum?]
      if any? slum-patches
      [
        let min-avg-maintain min [avg-maintain] of slum-patches ;defining patches least average maintenance to pick one patch that meet this value
        if (min-avg-maintain <= min-regen-value) ;If minimum maintenance is below a defined threshold of 0.15 kick off regeneration logic
        [
          let min-patch one-of slum-patches with [(avg-maintain = min-avg-maintain)]
          patch-regeneration min-patch
      ]]
  ]
end

; stats functions for plots

to calc-overall-population
  set total-households-count 0
  set total-population 0
  ask patches[
    set total-population total-population + population-count
    set total-households-count total-households-count + num-household
  ]
end

to calc-overall-properties
  set total-residential-count 0
  set total-slum-count 0
  set total-occupied-count 0
  set total-available-count 0
  ask patches[
    set total-residential-count total-residential-count + (count propertys-here with [not slum?])
    set total-slum-count total-slum-count + (count propertys-here with [slum?])
    set total-occupied-count total-occupied-count + occupied-resedintal
    set total-available-count total-available-count + available-resedintal
  ]
end

to calc-average-house-val
  set average-rent-central 0
  set average-rent-outer 0
  set average-val-central 0
  set average-val-outer 0
  set average-rent-slum-central 0
  set average-rent-slum-outer 0
  set average-val-slum-central 0
  set average-val-slum-outer 0
  let slum-outer-count 0
  let slum-central-count 0
  let res-outer-count 0
  let res-central-count 0

  ask patches[
    ifelse central?
    [
      ask propertys-here[
        ifelse slum?
        [
          set slum-central-count slum-central-count + 1
          set average-rent-slum-central average-rent-slum-central + rent
          set average-val-slum-central average-val-slum-central + value
        ]
        [
          set res-central-count res-central-count + 1
          set average-rent-central average-rent-central + rent
          set average-val-central average-val-central + value
        ]
      ]
    ]
    [
      ask propertys-here[
        ifelse slum?
        [
          set slum-outer-count slum-outer-count + 1
          set average-rent-slum-outer average-rent-slum-outer + rent
          set average-val-slum-outer average-val-slum-outer + value
        ]
        [
          set res-outer-count res-outer-count + 1
          set average-rent-outer average-rent-outer + rent
          set average-val-outer average-val-outer + value
        ]
      ]
    ]
  ]

  ifelse (slum-central-count > 0)
  [
    set average-rent-slum-central average-rent-slum-central / slum-central-count
    set average-val-slum-central average-val-slum-central / slum-central-count
  ]
  [
    set average-rent-slum-central 0
    set average-val-slum-central 0
  ]
  ifelse (slum-outer-count > 0)
  [
    set average-rent-slum-outer average-rent-slum-outer / slum-outer-count
    set average-val-slum-outer average-val-slum-outer / slum-outer-count
  ]
  [
    set average-rent-slum-outer 0
    set average-val-slum-outer 0
  ]

  set average-rent-central average-rent-central / res-central-count
  set average-val-central average-val-central / res-central-count
  set average-rent-outer average-rent-outer / res-outer-count
  set average-val-outer average-val-outer / res-outer-count

end

to calc-searching-count
  set resident-searching-count 0
  set refugees-searching-count 0

  ask households
  [
    if search?
    [
      set resident-searching-count resident-searching-count + 1
    ]
  ]
  ask refugees-households
  [
    if search?
    [
      set refugees-searching-count refugees-searching-count + 1
    ]
  ]
end
@#$#@#$#@
GRAPHICS-WINDOW
356
10
929
584
-1
-1
13.8
1
10
1
1
1
0
0
0
1
-20
20
-20
20
0
0
1
Month
30.0

BUTTON
6
10
69
43
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
81
11
144
44
NIL
go 
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
173
133
345
166
wet-land-percent
wet-land-percent
0
10
5.0
1
1
NIL
HORIZONTAL

SLIDER
0
168
243
201
unsuitable-for-construction-percent
unsuitable-for-construction-percent
0
10
5.0
1
1
NIL
HORIZONTAL

SLIDER
0
301
172
334
cost-of-living
cost-of-living
100
1000
100.0
1
1
NIL
HORIZONTAL

SLIDER
2
234
174
267
refugees-shock
refugees-shock
0
100
50.0
1
1
NIL
HORIZONTAL

SLIDER
2
266
212
299
refugees-income-per-person
refugees-income-per-person
200
500
200.0
1
1
NIL
HORIZONTAL

SLIDER
1
335
225
368
central-property-occupied-rate
central-property-occupied-rate
0
100
70.0
1
1
NIL
HORIZONTAL

SLIDER
0
367
215
400
outer-property-occupied-rate
outer-property-occupied-rate
0
100
50.0
1
1
NIL
HORIZONTAL

SLIDER
0
99
172
132
initial-GDP
initial-GDP
0
10
5.0
1
1
NIL
HORIZONTAL

SLIDER
173
98
345
131
initial-inflation
initial-inflation
0
10
2.0
1
1
NIL
HORIZONTAL

SLIDER
0
133
172
166
central-area
central-area
0
1
0.3
.1
1
NIL
HORIZONTAL

PLOT
939
10
1229
160
Properties Count
Month
Count
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Residential" 1.0 0 -5516827 true "" "plot total-residential-count"
"Slum" 1.0 0 -5204280 true "" "plot total-slum-count"
"Res Occuiped" 1.0 0 -5509967 true "" "plot total-occupied-count"
"Res Available" 1.0 0 -526419 true "" "plot total-available-count"

PLOT
939
164
1229
314
Properties Average Rent
Month
Average Rent
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Central-Slum" 1.0 0 -612749 true "" "plot average-rent-slum-central"
"Central-Res" 1.0 0 -11783835 true "" "plot average-rent-central"
"Outer-Slum" 1.0 0 -12345184 true "" "plot average-rent-slum-outer"
"Outer-Res" 1.0 0 -13840069 true "" "plot average-rent-outer"

SLIDER
2
202
174
235
refugees-shock-count
refugees-shock-count
0
10
4.0
1
1
NIL
HORIZONTAL

CHOOSER
0
53
164
98
policy-enforcement-level
policy-enforcement-level
"High" "Medium" "Low"
2

SWITCH
168
56
299
89
Regeneration
Regeneration
0
1
-1000

BUTTON
156
12
219
45
step
go
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

PLOT
939
317
1230
467
Households Searching Counts
Months
Count
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Residents" 1.0 0 -2674135 true "" "plot resident-searching-count"
"Refugees" 1.0 0 -16777216 true "" "plot refugees-searching-count"

MONITOR
939
468
1082
513
NIL
total-households-count
17
1
11

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
