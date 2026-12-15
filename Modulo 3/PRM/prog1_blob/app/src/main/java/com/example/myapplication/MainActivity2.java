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
import android.widget.TextView;
import android.widget.Toast;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;

import com.koushikdutta.ion.Ion;

import java.io.IOException;

public class MainActivity2 extends AppCompatActivity {

    private static final String TAG = "CAMPO_BLOB";

    private ImageView fotop;
    private EditText txtsenhax;
    private TextView lbllogin;

    private String fotoNova = null;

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
        setContentView(R.layout.activity_main2);

        fotop = findViewById(R.id.fotop);
        lbllogin = findViewById(R.id.lbllogin);
        txtsenhax = findViewById(R.id.txtsenhax);

        Bitmap b = FotoUtil.deBase64(MainActivity.fotox);
        if (b != null) {
            fotop.setImageBitmap(b);
        } else {
            fotop.setImageResource(R.drawable.ic_foto_vazia);
        }
        lbllogin.setText(MainActivity.loginx);
        txtsenhax.setText(MainActivity.senhax);

        findViewById(R.id.btfoto2).setOnClickListener(v -> abrirGaleria());
        findViewById(R.id.button3).setOnClickListener(v ->
                startActivity(new Intent(MainActivity2.this, MainActivity3.class)));
        findViewById(R.id.button4).setOnClickListener(v -> alterar());
        findViewById(R.id.button5).setOnClickListener(v -> confirmarDelecao());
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
            String base64 = FotoUtil.paraBase64(bmp);
            Bitmap previa = FotoUtil.deBase64(base64);
            if (previa != null) {
                fotop.setImageBitmap(previa);
                fotoNova = base64;
            }
        } catch (IOException | RuntimeException | OutOfMemoryError e) {
            Log.e(TAG, "Falha ao ler a foto", e);
            mostrar("Nao foi possivel usar essa foto");
        }
    }

    private void alterar() {
        final String senha = txtsenhax.getText().toString();
        if (senha.isEmpty()) {
            mostrar("A senha nao pode ficar vazia");
            return;
        }
        final String fotoEnviar = (fotoNova != null) ? fotoNova : MainActivity.fotox;

        Ion.with(this)
                .load(Servidor.HOST + "alterarf.php")
                .setBodyParameter("usuario", lbllogin.getText().toString())
                .setBodyParameter("senha", senha)
                .setBodyParameter("foto", fotoEnviar)
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        Log.e(TAG, "Falha ao alterar", e);
                        mostrar("Erro de comunicacao com o servidor");
                        return;
                    }
                    if ("ok".equals(Servidor.texto(result, "status"))) {
                        MainActivity.senhax = senha;
                        MainActivity.fotox = fotoEnviar;
                        fotoNova = null;
                        mostrar("Alterado com sucesso");
                    } else {
                        mostrar("Erro de alteracao");
                    }
                });
    }

    private void confirmarDelecao() {
        new AlertDialog.Builder(this)
                .setTitle("Deletar usuario")
                .setMessage("Deseja mesmo deletar " + lbllogin.getText() + "?")
                .setPositiveButton("Deletar", (dialogo, qual) -> deletar())
                .setNegativeButton("Cancelar", null)
                .show();
    }

    private void deletar() {
        Ion.with(this)
                .load(Servidor.HOST + "deletarf.php")
                .setBodyParameter("usuario", lbllogin.getText().toString())
                .setBodyParameter("senha", txtsenhax.getText().toString())
                .asJsonObject()
                .setCallback((e, result) -> {
                    if (e != null || result == null) {
                        Log.e(TAG, "Falha ao deletar", e);
                        mostrar("Erro de comunicacao com o servidor");
                        return;
                    }
                    if ("ok".equals(Servidor.texto(result, "status"))) {
                        mostrar("Deletado com sucesso");
                        MainActivity.loginx = "";
                        MainActivity.senhax = "";
                        MainActivity.fotox = "";
                        finish();
                    } else {
                        mostrar("Erro de delecao (confira a senha)");
                    }
                });
    }

    private void mostrar(String mensagem) {
        Toast.makeText(getApplicationContext(), mensagem, Toast.LENGTH_LONG).show();
    }
}
