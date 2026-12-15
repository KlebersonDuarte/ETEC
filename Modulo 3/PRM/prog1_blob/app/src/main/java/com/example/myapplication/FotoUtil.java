package com.example.myapplication;

import android.content.ContentResolver;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.net.Uri;
import android.util.Base64;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;

public final class FotoUtil {

    private static final int MAX_LADO = 640;
    private static final int QUALIDADE = 80;

    private FotoUtil() { }

    public static Bitmap carregar(ContentResolver cr, Uri uri) throws IOException {

        BitmapFactory.Options op = new BitmapFactory.Options();
        op.inJustDecodeBounds = true;
        InputStream in = cr.openInputStream(uri);
        if (in == null) {
            throw new IOException("Nao foi possivel abrir a imagem");
        }
        try {
            BitmapFactory.decodeStream(in, null, op);
        } finally {
            in.close();
        }
        if (op.outWidth <= 0 || op.outHeight <= 0) {
            throw new IOException("Arquivo nao e uma imagem valida");
        }

        int amostra = 1;
        while (op.outWidth / amostra > MAX_LADO * 2 || op.outHeight / amostra > MAX_LADO * 2) {
            amostra *= 2;
        }
        op.inJustDecodeBounds = false;
        op.inSampleSize = amostra;
        in = cr.openInputStream(uri);
        if (in == null) {
            throw new IOException("Nao foi possivel abrir a imagem");
        }
        Bitmap bmp;
        try {
            bmp = BitmapFactory.decodeStream(in, null, op);
        } finally {
            in.close();
        }
        if (bmp == null) {
            throw new IOException("Falha ao decodificar a imagem");
        }

        int graus = 0;
        in = cr.openInputStream(uri);
        if (in != null) {
            try {
                ExifInterface exif = new ExifInterface(in);
                int o = exif.getAttributeInt(ExifInterface.TAG_ORIENTATION,
                        ExifInterface.ORIENTATION_NORMAL);
                if (o == ExifInterface.ORIENTATION_ROTATE_90) {
                    graus = 90;
                } else if (o == ExifInterface.ORIENTATION_ROTATE_180) {
                    graus = 180;
                } else if (o == ExifInterface.ORIENTATION_ROTATE_270) {
                    graus = 270;
                }
            } catch (IOException ignorado) {
                graus = 0;
            } finally {
                in.close();
            }
        }

        int maior = Math.max(bmp.getWidth(), bmp.getHeight());
        float escala = maior > MAX_LADO ? (float) MAX_LADO / maior : 1f;
        if (escala == 1f && graus == 0) {
            return bmp;
        }
        Matrix m = new Matrix();
        m.postScale(escala, escala);
        m.postRotate(graus);
        Bitmap pronto = Bitmap.createBitmap(bmp, 0, 0, bmp.getWidth(), bmp.getHeight(), m, true);
        if (pronto != bmp) {
            bmp.recycle();
        }
        return pronto;
    }

    public static String paraBase64(Bitmap bmp) {
        ByteArrayOutputStream saida = new ByteArrayOutputStream();
        bmp.compress(Bitmap.CompressFormat.JPEG, QUALIDADE, saida);
        return Base64.encodeToString(saida.toByteArray(), Base64.NO_WRAP);
    }

    public static Bitmap deBase64(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        try {
            byte[] bytes = Base64.decode(s, Base64.DEFAULT);
            return BitmapFactory.decodeByteArray(bytes, 0, bytes.length);
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
}
