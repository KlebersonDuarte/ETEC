package com.example.myapplication;

import android.os.Bundle;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import com.koushikdutta.ion.Ion;

public class MainActivity2 extends AppCompatActivity {

    private static final String HOST =
            "https://tcc3edsmodetecgr2.websiteseguro.com/";

    private EditText txtSenha, txtNome, txtEmail,txtFoto;
    private TextView lblUsuario;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main2);

        lblUsuario = findViewById(R.id.lblUsuario);
        txtSenha = findViewById(R.id.txtSenha);
        txtNome = findViewById(R.id.txtNome);
        txtEmail = findViewById(R.id.txtEmail);
        txtFoto = findViewById(R.id.txtFoto);

        carregarDados();

        findViewById(R.id.btnAlterar).setOnClickListener(v -> alterar());
        findViewById(R.id.btnDeletar).setOnClickListener(v -> deletar());
    }

    private void carregarDados() {
        lblUsuario.setText("Bem-vindo, " + MainActivity.nomeUsuario);
        txtSenha.setText(MainActivity.senhaUsuario);
        txtNome.setText(MainActivity.nomeUsuario);
        txtEmail.setText(MainActivity.emailUsuario);
        txtFoto.setText(MainActivity.fotoUsuario);
    }

    private void alterar() {
        Ion.with(this)
                .load(HOST + "alterar.php")
                .setBodyParameter("cod", String.valueOf(MainActivity.codUsuario))
                .setBodyParameter("senha", txtSenha.getText().toString())
                .setBodyParameter("nome", txtNome.getText().toString().trim())
                .setBodyParameter("email", txtEmail.getText().toString().trim())
                .setBodyParameter("foto", txtFoto.getText().toString().trim())
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        mostrar("Erro de comunicação com a API.");
                        return;
                    }
                    mostrar(result.get("mensagem").getAsString());
                });
    }

    private void deletar() {
        Ion.with(this)
                .load(HOST + "deletar.php")
                .setBodyParameter("cod", String.valueOf(MainActivity.codUsuario))
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        mostrar("Erro de comunicação com a API.");
                        return;
                    }

                    mostrar(result.get("mensagem").getAsString());

                    if ("ok".equals(result.get("status").getAsString())) {
                        finish();
                    }
                });
    }

    private void mostrar(String mensagem) {
        Toast.makeText(this, mensagem, Toast.LENGTH_LONG).show();
    }
}
