@IsTest(SeeAllData=true)
private class P11CalendarTest {
    private static Id calendar() { return [SELECT Id FROM BusinessHours WHERE Name='P11_Madrid_v1' AND IsActive=true LIMIT 1].Id; }
    private static void expect(Datetime start,Datetime expected) { System.assertEquals(expected,BusinessHours.addGmt(calendar(),P11CaseService.minute(start),3600000L)); }
    @IsTest static void insideAndMinuteFloor() { expect(Datetime.newInstanceGmt(2026,12,7,8,0,59),Datetime.newInstanceGmt(2026,12,7,9,0,0)); }
    @IsTest static void outsideAndWeekend() { expect(Datetime.newInstanceGmt(2026,12,4,17,0,0),Datetime.newInstanceGmt(2026,12,7,9,0,0)); expect(Datetime.newInstanceGmt(2026,12,5,12,0,0),Datetime.newInstanceGmt(2026,12,7,9,0,0)); }
    @IsTest static void endOfDay() { expect(Datetime.newInstanceGmt(2026,12,4,15,30,0),Datetime.newInstanceGmt(2026,12,7,8,30,0)); }
    @IsTest static void demonstrationHoliday() { expect(Datetime.newInstanceGmt(2026,12,8,8,0,0),Datetime.newInstanceGmt(2026,12,9,9,0,0)); System.assertEquals(false,BusinessHours.isWithin(calendar(),Datetime.newInstanceGmt(2026,12,8,12,0,0))); }
    @IsTest static void daylightSavingSpring() { expect(Datetime.newInstanceGmt(2026,3,27,15,30,0),Datetime.newInstanceGmt(2026,3,30,7,30,0)); }
    @IsTest static void daylightSavingAutumn() { expect(Datetime.newInstanceGmt(2026,10,23,14,30,0),Datetime.newInstanceGmt(2026,10,26,8,30,0)); }
    @IsTest static void exactClosingBoundary() { System.assertEquals(Datetime.newInstanceGmt(2026,12,7,16,0,0),BusinessHours.addGmt(calendar(),Datetime.newInstanceGmt(2026,12,7,8,0,0),28800000L)); }
    @IsTest static void versionedHoursAndZoneFollowTheirSnapshot() {
        BusinessHours bh=new BusinessHours(Name='P11_Canary_v2',TimeZoneSidKey='Atlantic/Canary');
        for(String day:new List<String>{'Monday','Tuesday','Wednesday','Thursday','Friday'}) { bh.put(day+'StartTime',Time.newInstance(8,0,0,0));bh.put(day+'EndTime',Time.newInstance(16,0,0,0)); }
        String published=JSON.serialize(new Map<String,Object>{'version'=>bh.Name,'timeZone'=>bh.TimeZoneSidKey,'weekdays'=>new List<Integer>{1,2,3,4,5},'start'=>'08:00','end'=>'16:00','holidays'=>new List<Object>(),'precision'=>'minute-floor','boundary'=>'effective <= due'});
        System.assertEquals('Atlantic/Canary',P11CaseService.validateHours(bh,published).get('timeZone'));
        bh.MondayStartTime=Time.newInstance(9,0,0,0);Boolean rejected=false;try { P11CaseService.validateHours(bh,published); } catch(P11CaseService.P11Exception ex) { rejected=true; }System.assert(rejected);
    }
    @IsTest static void holidayProbeUsesCalendarZoneInsteadOfUserZone() {
        System.assertEquals(Datetime.newInstanceGmt(2026,12,8,0,0,0),P11CaseService.holidayProbe(Date.newInstance(2026,12,8),'Pacific/Auckland','09:00','17:00'));
    }
    @IsTest static void publicationV2HasIndependentHolidayAssociations() {
        Id first=calendar(),second=[SELECT Id FROM BusinessHours WHERE Name='P11_Madrid_v2' AND IsActive=true].Id;System.assertNotEquals(first,second);
        Datetime start=Datetime.newInstanceGmt(2027,1,7,8,0,0);
        System.assert(BusinessHours.isWithin(first,start.addHours(2)));System.assertEquals(false,BusinessHours.isWithin(second,start.addHours(2)));
        System.assertEquals(Datetime.newInstanceGmt(2027,1,7,9,0,0),BusinessHours.addGmt(first,start,3600000));
        System.assertEquals(Datetime.newInstanceGmt(2027,1,8,9,0,0),BusinessHours.addGmt(second,start,3600000));
    }
}
