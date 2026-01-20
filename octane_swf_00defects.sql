/* Name data Sheet in Excel: Defects */
--Defects Original_ID = BG_USER_23 is NULL*/
--ALTER SESSION SET TIME_ZONE = 'America/Santiago';
--select sysdate, CURRENT_TIMESTAMP, SYSTIMESTAMP, SESSIONTIMEZONE  from dual;
-- Octane Server TZ (Santiago is still in -1, clashesh with loal TZ -4 and create deviations on all dates)
SELECT 
 BUG.BG_BUG_ID AS "Defect ID",  --OK (but need map to original value)
 DECODE(BUG.BG_USER_01,'Environment Issue','Issue','Query','Issue','Performance Improvement','SR','New Requirement','CR','Documentation and Design','Documentation',BUG.BG_USER_01) AS "Type", --OK, but need new use rules or replce allocated by New
 BUG.BG_STATUS AS "Status" , --OK with: Ready_To_Test replaces Ready_For_Retest and Allocated replaces New while Deferred is introduced
 DECODE(BUG.BG_SEVERITY,'Critical', '01-Critical','High', '02-High','Medium', '03-Medium','Low','04-Low',BUG.BG_SEVERITY)AS "Severity",  --Ok
 -- Lost data from original BUG.BG_DETECTION_VERSION customizatiom, switch to BG_USER_110/BG_USER_69 with rule to accept PI*,PMX* and all rest be labeled NOSWF
 -- BG_DETECTED_IN_REL values can be used, once needed releases are created and data manually fixed for consistency
 CASE
    WHEN BUG.BG_USER_110 LIKE 'PI%' AND SUBSTR(BUG.BG_USER_69,1,3) <> 'PMX' THEN BUG.BG_USER_110
    WHEN BUG.BG_USER_110 LIKE 'PI%' AND SUBSTR(BUG.BG_USER_69,1,3) = 'PMX' THEN 'PMX'
    WHEN BUG.BG_USER_110 LIKE 'PMX%' THEN 'PMX'  -- to simplify, bellow in detected in package original 110 content is kept
    WHEN BUG.BG_USER_110 = 'Versions' THEN DECODE(SUBSTR(BUG.BG_USER_69,1,2),'PM','PMX','PI',BUG.BG_USER_69,'NOSWF')
    WHEN BUG.BG_USER_69 LIKE 'PMX%' THEN 'PMX'  --- below in detected in package original content is preserved BUG.BG_USER_69
    WHEN RELEASES.REL_NAME = 'PMX CHILE' THEN 'PMX' 
    WHEN RELEASES.REL_NAME LIKE 'SWF%' THEN SUBSTR(RELEASES.REL_NAME,5,6) --assuming PIs won't live forever...
    ELSE 'NOSWF' -- this seems to be the closes to original DropLabel
 END AS "Detected In Drop", -- +/-OK. Se details bellow
 NULL AS "CR TAG", --NOK. BUG.BG_USER_83 customized data was lost, manual retagging on a need basis may be evaluated until the "application" moules data is replicated or parsed
 BG_USER_145 AS "Detected in Env", -- NOK. customized BUG.BG_USER_03 no longer holds Detected ENV for old data, no other column does, data is lost, BG_USER_145 has data for new defects
 CASE
    WHEN BUG.BG_DETECTION_DATE IS NULL THEN TO_CHAR(BUG.BG_USER_24, 'DD/MM/YYYY') 
    ELSE TO_CHAR(BUG.BG_DETECTION_DATE, 'DD/MM/YYYY')  
 END AS "Detection Date", -- +/-OK. BG_DETECTION_TIME doesn't exist, DETECTION_DATE has old data without time for old defects but is NULL for new cases where BG_VTS seems to have valid values, not VTS has wrong value for older cases as seems to hold migration day. Decode/Patching needed
 TO_CHAR(BUG.BG_USER_44,'DD/MM/YYYY') AS "Date Planned Delivery", -- +/-OK.customization data moved to bg_user_44 "DUE DATE", old Planned Delivery Data is Lost. No KPI impact.
 TO_CHAR(BUG.BG_USER_138,'DD/MM/YYYY HH24:MI:SS') AS "Last Status Update" , -- Ok. moved to BG_USER_138, minimal data validation needed 
  CASE
    WHEN BUG.BG_USER_113 IS NOT NULL THEN DECODE(UPPER(SUBSTR(BUG.BG_USER_113,18,3)),'AMD','AMDOCS','TEL','CUSTOMER','UNK')
    WHEN BUG.BG_USER_80 = 'Non DOX' THEN 'CUSTOMER'
    ELSE 'AMDOCS'
 END AS "Owner",
 --Responsible App, DOMAIN changed: In BUG.BG_USER_113 thee is old value with a prefix: 'Detected in App: ', new colum BUG.BG_USER_80 has different domain. 
 -- Both columns have unmatching values for cases when BG_USER_113 has data. NON_DOX new value has no match for its app in same column
 --Responsible App when NonDOx will need a different mapping, for ownership a mix need be done.
 ---see comment abobve, new domain mapped to BG_USER_80 (FOR DOX) AND bg_user_100 (FOR nON dox)
 CASE
    WHEN BUG.BG_USER_113 IS NOT NULL THEN SUBSTR(BUG.BG_USER_113,18,50)
    WHEN BUG.BG_USER_80 = 'Non DOX' THEN BUG.BG_USER_100
    ELSE BUG.BG_USER_80
 END AS "Responsible App", -- +/-OK, unification of App names for DOX needs special mapping, not impacting KPI. data present for new items, for old data shows 'qcadmi@amdocs.com' in which case map should go to BG_USER_77 but new and old user names won't match. 
 NULL AS "Dependency Defect", -- +/-OK. data & customization BUG.BG_USER_76 LOST, feature now is "link" between defects that needs remaping.
 -- Detected By | Assigned To : Fix/Patch need for old data to be consistent, updating 'qcadmi@amdocs.com' with equivalent newer user names when feasible, needed to asing proper Tester/Developer efficiency checks
 -- Impacts "cancellation PI' for transition PIs (10 to 12)
 CASE 
    WHEN BUG.BG_DETECTED_BY <> 'qcadmin@amdocs.com' THEN REGEXP_REPLACE(LOWER(BUG.BG_DETECTED_BY), '[^[:print:]]', '')
    ELSE REGEXP_REPLACE(LOWER(SUBSTR(BUG.BG_USER_77,INSTR(BUG.BG_USER_77,':')+2,40)), '[^[:print:]]', '')
 END As "Detected By", -- +/-OK, see above explanation
 BUG.BG_RESPONSIBLE AS "Assigned To", -- +/-OK. data present for new items; original asignee data is LOST, affects responsible performance tracking
 ---Tested By : Customization Value moved from BG_USER_34 to BG_USER_93 (Asigned to tester), but Actual QA Owner in New Interface maps to BG_USER_107, so a mixed mapping is needed, and data patching of equivalent user name later
  CASE
   WHEN BUG.BG_USER_93 IS NULL THEN LOWER(BUG.BG_USER_107)
   ELSE LOWER(BUG.BG_USER_93)
 END AS "Tested By" ,  -- +/-OK, no impact on KPIs but on tester performance assesment
 BUG.BG_USER_109 AS "Closed By", -- -/-OK-. stomization on BG_USER_36 Lost, old data in BG_USER_109 'QC_Closed By' newer cases do not have that value. no kpi impact
 BUG.BG_USER_17 AS "Detection Phase", -- +/-OK. Customization old value BG_USER_05 seems to be in BG_USER_68, but also BG_USER_17 is mapped with New Domain - values assigned to old cases seems random within the domain, for nwer cases data must beassesed. No risk for KPI
 CASE
    WHEN BUG.BG_USER_110 LIKE 'PI%' AND SUBSTR(BUG.BG_USER_69,1,3) <> 'PMX' THEN BUG.BG_USER_110
    WHEN BUG.BG_USER_110 LIKE 'PI%' AND SUBSTR(BUG.BG_USER_69,1,3) = 'PMX' THEN 'PMX'
    WHEN BUG.BG_USER_110 LIKE 'PMX%' THEN BUG.BG_USER_110  --preserve PMX-UAT/PMX-BUAT due to lack of "phase" value in Octane
    WHEN BUG.BG_USER_110 = 'Versions' THEN DECODE(SUBSTR(BUG.BG_USER_69,1,2),'PM','PMX','PI',BUG.BG_USER_69,'NOSWF')
    WHEN BUG.BG_USER_69 LIKE 'PMX%' THEN BUG.BG_USER_69
    WHEN RELEASES.REL_NAME = 'PMX CHILE' THEN 'PMX' 
    WHEN RELEASES.REL_NAME LIKE 'SWF%' THEN SUBSTR(RELEASES.REL_NAME,5,6) --assuming PIs won't live forever...
    ELSE 'NOSWF' -- this seems to be the closes to original DropLabel
 END AS "Detected in Package", -- +/-OK. old data was not fully consistent, same rule as for Drop to assing a Package/Release will be used, it'll be use to "deduct" OLD TEST PHASE which is not preserved in BUG.BG_USER_17
 BUG.BG_SUMMARY AS "Summary" ,  --OK.
 BUG.BG_USER_21 AS "Core Defect Ind",  -- +/-OK. Original Core Case IN = Y/N in BG_USER_16 lost, new attribute "Core Case Type" (BG_USER_21) has different domain but is null in all cases
 BUG.BG_USER_32 AS "Core Defect ID"  , -- +/-OK. Original Core Case ID in BG_USER_17 lost, new attribute "Core Defect Id" (BG_USER_32), is mostly null with few values not concistent with core cases ids.
 BUG.BG_USER_56 AS "HF ID", -- +/-OK. Remapped from BG_USER_30 to BG_USER_56, mostly nulls, few elements have data to be contrasted with last extract. differences won't impact KPI
 BUG.BG_USER_78 AS "RCA", -- +/-OK. customizxaton changed from BG_USER_99 to BG_USER_78 - new extract to be compared with old, differences won't impact KPI but new RC logic needs mapping.
 DECODE(BUG.BG_STATUS,'Closed', 'Done', 'Cancelled', 'Done', 'In Progress') AS "Status Category",  -- OK, domain changed applied to rule
 DECODE(NVL(TO_NUMBER(BUG.BG_USER_49),0)-1,-1,0,NVL(TO_NUMBER(BUG.BG_USER_49),0)-1) AS "Resp App Changes" ,  -- +/-Ok. Mapped from BG_USER_49 to to BG_USER_131, values to be contrasted against last extract
 CONCAT(
    CONCAT(
        DECODE(UPPER(SUBSTR(BUG.BG_USER_113,18,3)),'AMD','A ','TEL','C ',NULL,DECODE(BUG.BG_USER_80,'Non DOX','C ','A '),'A '),
        BUG.BG_BUG_ID
        ), 
        DECODE(BUG.BG_STATUS,'Closed', '-C', 'Cancelled', '-N','Ready_To_Test','-R','Retest Blocked','-B','-I')) AS "ID TAG Text",
 TO_CHAR(BUG.BG_USER_24,'DD/MM/YYYY') AS "Allocated Date",
 TO_CHAR(BUG.BG_USER_135,'DD/MM/YYYY') AS "First Assigned Date", --KPI needs to asses 'last time' it was properly assignedto one OWNER (DOX/CUSTOMER but not individual app)
 TO_CHAR(BUG.BG_USER_28,'DD/MM/YYYY') AS "Date Last Assigned",  --KPI needs to asses 'last time' it was properly assigned to one OWNER (DOX/CUSTOMER but not individual app)
 TO_CHAR(BUG.BG_USER_27,'DD/MM/YYYY') AS "Date Last Answered",
 TO_CHAR(BUG.BG_USER_136,'DD/MM/YYYY') AS "Date Last Fixed",
 TO_CHAR(BUG.BG_USER_43,'DD/MM/YYYY') AS "Date Last DCC",
 TO_CHAR(BUG.BG_USER_140,'DD/MM/YYYY') AS "Date Last RFT",
 TO_CHAR(BUG.BG_USER_29,'DD/MM/YYYY') AS "Date Last Cancelled",
 TO_CHAR(BUG.BG_USER_138,'DD/MM/YYYY') AS "Date Last Closed",  -- NOK. Closue Date not available, it'll be mapped to last upate
 TO_CHAR(BUG.BG_USER_141,'DD/MM/YYYY') AS "Date RespApp Changed",  --NOK. It has date when app switched, not switched between DOX/NonDOX which we need to track for SLA
 BUG.BG_USER_120 AS "DCC Count",
 NULL AS "Org Chg Count",
 NULL AS "ReOpen Count",
 --- bellow are temporary control attributes to validate drop assigment logic
 BUG.BG_USER_07 AS "Modules",  -- application modules for further drop Logic Check up
 BUG.BG_USER_69 AS "_bg69_qc_det_pck", -- "QC Detected In package" - control field for drop new logic validation
 BUG.BG_USER_110 AS "_bg110_qc_del_ver", -- "QC_Delivered in Version" - control field for drop new logic validation
 BUG.BG_DETECTED_IN_REL AS "Detected In Rel", -- control field for drop new logic validation
 RELEASES.REL_NAME AS "Detected Release Name",  -- Control column, is name of "detected in rel" attribute. RELEASES entity seems not tobe updated as frequent as BUGS and other objetcs. RELEASES will be used to identify PIs in Octane era.
 BUG.BG_TARGET_REL AS "Target Release"-- control column. 
FROM
  TEF_CHILE_UAT_OCT_TRN.BUG
  LEFT JOIN TEF_CHILE_UAT_OCT_TRN.RELEASES ON BUG.BG_DETECTED_IN_REL = RELEASES.REL_ID
  /*(SELECT  TO_NUMBER(LOG.AU_ENTITY_ID) AS BUG_ID,
           LOG.AU_USER AS DONE_BY,
           LOG.AU_TIME AS OPE_DATETIME
   FROM    TEF_CHILE_UAT_OCT_TRN.AUDIT_PROPERTIES PROP /,
           TEF_CHILE_UAT_OCT_TRN.AUDIT_LOG LOG
   WHERE   PROP.AP_ACTION_ID = LOG.AU_ACTION_ID AND
           PROP.AP_PROPERTY_NAME = 'Status' AND
           PROP.AP_NEW_VALUE = 'Open' AND
           PROP.AP_TABLE_NAME = 'BUG' AND
           LOG.AU_ENTITY_TYPE = 'BUG' AND
           PROP.AP_OLD_VALUE is null AND
           LOG.AU_TIME >= TO_DATE('2021-01-01','YYYY-MM-DD')
    ORDER BY 1 DESC, LOG.AU_TIME DESC ) BUG_DT */
WHERE
   /*BUG.BG_BUG_ID = BUG_DT.BUG_ID   AND */ 
   (BUG.BG_DETECTION_DATE >= TO_DATE('2021-06-01','YYYY-MM-DD') OR BUG.BG_DETECTION_DATE IS NULL)
   --AND BUG.BG_BUG_ID in (481869,480845,480843,480825,480792,480671,479087,479086,479083,479080,479078,479041,478663)
ORDER BY BUG.BG_BUG_ID DESC



