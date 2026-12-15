package com.example.myapplication;

import android.os.Bundle;
import android.util.Log;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.ListView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.koushikdutta.ion.Ion;

import java.util.ArrayList;
import java.util.List;

public class MainActivity3 extends AppCompatActivity {

    private static final String TAG = "CAMPO_BLOB";

    private ListView lista;
    private EditText txtpesq;
    private final List<String> listaprod = new ArrayList<>();
    private ArrayAdapter<String> adap;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main3);

        lista = findViewById(R.id.lista);
        txtpesq = findViewById(R.id.txtpesq);

        adap = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, listaprod);
        lista.setAdapter(adap);

        findViewById(R.id.button6).setOnClickListener(v -> listar());
        lista.setOnItemClickListener((parent, view, position, id) ->
                Toast.makeText(getApplicationContext(), listaprod.get(position),
                        Toast.LENGTH_SHORT).show());

        listar();
    }

    private void listar() {
        Ion.with(this)
                .load(Servidor.HOST + "listarf.php")
                .setBodyParameter("nome", txtpesq.getText().toString().trim())
                .asJsonArray()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        Log.e(TAG, "Falha ao listar", e);
                        Toast.makeText(getApplicationContext(),
                                "Erro de comunicacao com o servidor", Toast.LENGTH_LONG).show();
                        return;
                    }
                    listaprod.clear();
                    for (int i = 0; i < result.size(); i++) {
                        JsonObject item = result.get(i).getAsJsonObject();
                        listaprod.add(Servidor.texto(item, "cod") + "   " + Servidor.texto(item, "login"));
                    }
                    adap.notifyDataSetChanged();
                    if (listaprod.isEmpty()) {
                        Toast.makeText(getApplicationContext(),
                                "Nenhum usuario encontrado", Toast.LENGTH_SHORT).show();
                    }
                });
    }
}
