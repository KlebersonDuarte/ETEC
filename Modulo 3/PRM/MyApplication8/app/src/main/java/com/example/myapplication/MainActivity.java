package com.example.myapplication;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.widget.EditText;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import com.google.gson.JsonObject;
import com.koushikdutta.async.future.FutureCallback;
import com.koushikdutta.ion.Ion;

public class MainActivity extends AppCompatActivity {

    // Troque somente se o caminho dos PHPs na hospedagem for diferente.
    private static final String HOST =
            "https://tcc3edsmodetecgr2.websiteseguro.com/";

    private EditText txtSenha, txtNome, txtEmail;
    public static int codUsuario;
    public static String loginUsuario, senhaUsuario, nomeUsuario, emailUsuario, fotoUsuario;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
                txtSenha = findViewById(R.id.txtsenha);
        txtNome = findViewById(R.id.txtnome);
        txtEmail = findViewById(R.id.txtemail);

        findViewById(R.id.btnCadastrar).setOnClickListener(v -> cadastrar());
        findViewById(R.id.btnLogar).setOnClickListener(v -> logar());
    }

    private void cadastrar() {
        Ion.with(this)
                .load(HOST + "cadastrar.php")
                .setBodyParameter("senha", txtSenha.getText().toString())
                .setBodyParameter("nome", txtNome.getText().toString().trim())
                .setBodyParameter("email", txtEmail.getText().toString().trim())
                .setBodyParameter("foto", "vazio.jpg")
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null) {
                        Log.e("CADASTRO", "Falha na chamada", e);
                    }
                    if (e != null || result == null) {
                        mostrar("Erro de comunicação com a API.");
                        return;
                    }
                    mostrar(result.get("mensagem").getAsString());
                });
    }

    private void logar() {
        Ion.with(this)
                .load(HOST + "login.php")
                .setBodyParameter("email",txtEmail.getText().toString().trim())
                .setBodyParameter("senha", txtSenha.getText().toString())
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null) {
                        Log.e("CADASTRO", "Falha na chamada", e);
                    }
                    if (e != null || result == null) {
                        mostrar("Erro de comunicação com a API.");
                        return;
                    }

                    if ("ok".equals(result.get("status").getAsString())) {
                        JsonObject u = result.getAsJsonObject("usuario");

                        codUsuario = u.get("cod").getAsInt();
                        senhaUsuario = u.get("senha").getAsString();
                        nomeUsuario = u.get("nome").getAsString();
                        emailUsuario = u.get("email").getAsString();
                        fotoUsuario = u.get("foto").getAsString();

                        startActivity(new Intent(this, MainActivity2.class));
                    } else {
                        mostrar(result.get("mensagem").getAsString());
                    }
                });
    }

    private void mostrar(String mensagem) {
        Toast.makeText(this, mensagem, Toast.LENGTH_LONG).show();
    }
}
