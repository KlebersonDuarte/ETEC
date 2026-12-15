package com.example.myapplication;

import com.google.gson.JsonElement;
import com.google.gson.JsonObject;

public final class Servidor {

    public static final String HOST = "https://tcc3edsmodetecgr2.websiteseguro.com/blob/";

    private Servidor() { }
    
    public static String texto(JsonObject obj, String chave) {
        if (obj == null || !obj.has(chave)) {
            return "";
        }
        JsonElement el = obj.get(chave);
        if (el == null || el.isJsonNull()) {
            return "";
        }
        return el.getAsString();
    }
}
