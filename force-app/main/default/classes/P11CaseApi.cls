@RestResource(urlMapping='/p11/v1/cases/*')
global with sharing class P11CaseApi {
    @HttpPost global static void post() {
        RestContext.response.addHeader('Content-Type','application/json');
        try {
            P11CaseService.Command cmd=(P11CaseService.Command)JSON.deserializeStrict(RestContext.request.requestBody.toString(),P11CaseService.Command.class);
            P11CaseService.Result result=P11CaseService.execute(cmd);
            RestContext.response.statusCode=200; RestContext.response.responseBody=Blob.valueOf(JSON.serialize(result));
        } catch(P11CaseService.P11Exception ex) {
            RestContext.response.statusCode=ex.getMessage().startsWith('Conflicto:')?409:422;
            RestContext.response.responseBody=Blob.valueOf(JSON.serialize(new Map<String,String>{'message'=>ex.getMessage()}));
        } catch(Exception ex) {
            RestContext.response.statusCode=400; RestContext.response.responseBody=Blob.valueOf('{"message":"Solicitud de incidencia no válida. Compruebe los datos de entrada."}');
        }
    }
}
