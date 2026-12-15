package com.example.myapplication;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Bundle;
import android.provider.MediaStore;
import android.util.Log;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.Toast;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;

import com.koushikdutta.ion.Ion;

import java.io.IOException;

public class MainActivity extends AppCompatActivity {

    private static final String TAG = "CAMPO_BLOB";

    private EditText txtlogin, txtsenha;
    private ImageView foto;

    private String fotoEscolhida = "";

    public static String loginx = "", senhax = "", fotox = "";

    private final ActivityResultLauncher<Intent> galeria = registerForActivityResult(
            new ActivityResultContracts.StartActivityForResult(),
            resultado -> {
                if (resultado.getResultCode() == RESULT_OK
                        && resultado.getData() != null
                        && resultado.getData().getData() != null) {
                    mostrarFoto(resultado.getData().getData());
                }
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        txtlogin = findViewById(R.id.txtlogin);
        txtsenha = findViewById(R.id.txtsenha);
        foto = findViewById(R.id.foto);

        findViewById(R.id.btfoto).setOnClickListener(v -> abrirGaleria());
        findViewById(R.id.button).setOnClickListener(v -> inserir());
        findViewById(R.id.button2).setOnClickListener(v -> logar());
    }

    private void abrirGaleria() {
        Intent intent = new Intent(Intent.ACTION_PICK, MediaStore.Images.Media.EXTERNAL_CONTENT_URI);
        try {
            galeria.launch(intent);
        } catch (ActivityNotFoundException e) {
            mostrar("Nenhum aplicativo de galeria encontrado");
        }
    }

    private void mostrarFoto(Uri uri) {
        try {
            Bitmap bmp = FotoUtil.carregar(getContentResolver(), uri);
            fotoEscolhida = FotoUtil.paraBase64(bmp);
            // mostra exatamente o que sera gravado no banco
            Bitmap previa = FotoUtil.deBase64(fotoEscolhida);
            if (previa != null) {
                foto.setImageBitmap(previa);
            }
        } catch (IOException | RuntimeException | OutOfMemoryError e) {
            Log.e(TAG, "Falha ao ler a foto", e);
            mostrar("Nao foi possivel usar essa foto");
        }
    }

    private void inserir() {
        String login = txtlogin.getText().toString().trim();
        String senha = txtsenha.getText().toString();
        if (login.isEmpty() || senha.isEmpty()) {
            mostrar("Preencha login e senha");
            return;
        }

        Ion.with(this)
                .load(Servidor.HOST + "inserirf.php")
                .setBodyParameter("usuario", login)
                .setBodyParameter("senha", senha)
                .setBodyParameter("fotox", fotoEscolhida)
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        Log.e(TAG, "Falha no cadastro", e);
                        mostrar("Erro de comunicacao com o servidor");
                        return;
                    }
                    if ("ok".equals(Servidor.texto(result, "status"))) {
                        mostrar("Incluido com sucesso");
                    } else {
                        String msg = Servidor.texto(result, "mensagem");
                        mostrar(msg.isEmpty() ? "Erro ao cadastrar" : msg);
                    }
                });
    }

    private void logar() {
        String login = txtlogin.getText().toString().trim();
        String senha = txtsenha.getText().toString();
        if (login.isEmpty() || senha.isEmpty()) {
            mostrar("Preencha login e senha");
            return;
        }

        Ion.with(this)
                .load(Servidor.HOST + "loginf.php")
                .setBodyParameter("usuario", login)
                .setBodyParameter("senha", senha)
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        Log.e(TAG, "Falha no login", e);
                        mostrar("Erro de comunicacao com o servidor");
                        return;
                    }
                    if ("ok".equals(Servidor.texto(result, "status"))) {
                        loginx = login;
                        senhax = senha;
                        fotox = Servidor.texto(result, "foto");
                        startActivity(new Intent(MainActivity.this, MainActivity2.class));
                    } else {
                        mostrar("Login ou senha incorretos");
                    }
                });
    }

    private void mostrar(String mensagem) {
        Toast.makeText(getApplicationContext(), mensagem, Toast.LENGTH_LONG).show();
    }
}
