package com.guevara.eventoitch.util;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Constancia;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Reporte;
import com.guevara.eventoitch.model.Usuario;
import org.openpdf.text.Document;
import org.openpdf.text.Element;
import org.openpdf.text.Font;
import org.openpdf.text.FontFactory;
import org.openpdf.text.Image;
import org.openpdf.text.PageSize;
import org.openpdf.text.Paragraph;
import org.openpdf.text.Phrase;
import org.openpdf.text.pdf.PdfContentByte;
import org.openpdf.text.pdf.PdfPCell;
import org.openpdf.text.pdf.PdfPTable;
import org.openpdf.text.pdf.PdfWriter;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.net.URL;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * Genera con OpenPDF la constancia de participacion de un evento y los reportes.
 * El PDF se arma en memoria (ByteArrayOutputStream) y se regresa como arreglo de bytes;
 * el servicio de constancias es el que lo guarda en la carpeta de PDF.
 */
public class GeneradorPdf {

    // Nombre de la unica plantilla que hay por ahora (se guarda en la constancia)
    public static final String PLANTILLA = "Constancia de participacion v1";

    // Azul del Tecnologico y un gris para los textos secundarios
    private static final Color AZUL = new Color(27, 57, 106);
    private static final Color GRIS = new Color(90, 90, 90);

    private static final Font INSTITUCION = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 15, Font.NORMAL, AZUL);
    private static final Font PLANTEL = FontFactory.getFont(FontFactory.HELVETICA, 13, Font.NORMAL, AZUL);
    private static final Font TEXTO = FontFactory.getFont(FontFactory.HELVETICA, 12, Font.NORMAL, Color.BLACK);
    private static final Font TITULO = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 32, Font.NORMAL, AZUL);
    private static final Font NOMBRE = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 22, Font.NORMAL, Color.BLACK);
    private static final Font DATO = FontFactory.getFont(FontFactory.HELVETICA, 10, Font.NORMAL, GRIS);
    private static final Font FIRMA = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, Font.NORMAL, Color.BLACK);
    private static final Font PIE = FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 8, Font.NORMAL, GRIS);

    // Fechas con el nombre del mes en español: "13 de noviembre de 2026"
    private static final Locale ESPANOL = Locale.of("es", "MX");
    private static final DateTimeFormatter FECHA_LARGA = DateTimeFormatter.ofPattern("d 'de' MMMM 'de' yyyy", ESPANOL);

    public static byte[] generarConstancia(Constancia constancia, Agenda agenda, long diasAsistidos) {
        ByteArrayOutputStream salida = new ByteArrayOutputStream();
        Usuario participante = constancia.getEstudiante();
        Evento evento = constancia.getEvento();

        // 1. Se crea el documento: hoja tamaño carta ACOSTADA (rotate) y margenes de 50 puntos
        Document documento = new Document(PageSize.LETTER.rotate(), 50, 50, 40, 40);

        // 2. PdfWriter conecta el documento con la salida donde se escriben los bytes del PDF
        PdfWriter escritor = PdfWriter.getInstance(documento, salida);
        documento.addTitle("Constancia " + constancia.getFolioUnico());
        documento.addAuthor("EventoITCH");

        // 3. Se abre el documento para poder agregarle contenido
        documento.open();

        // 4. Marco azul alrededor de la hoja. PdfContentByte permite dibujar lineas y figuras
        PdfContentByte lienzo = escritor.getDirectContent();
        lienzo.setColorStroke(AZUL);
        lienzo.setLineWidth(3);
        lienzo.rectangle(25, 25, documento.getPageSize().getWidth() - 50, documento.getPageSize().getHeight() - 50);
        lienzo.stroke();

        // 5. Logos de extremo a extremo: TecNM a la izquierda e ITCH a la derecha.
        //    Se acomodan en una tabla de 2 columnas sin bordes (igual que las tablas de EmpleosMVC)
        PdfPTable logos = new PdfPTable(2);
        logos.setWidthPercentage(100);
        logos.addCell(celdaLogo("/static/images/logo-tecnm.png", Element.ALIGN_LEFT));
        logos.addCell(celdaLogo("/static/images/logo-itch.png", Element.ALIGN_RIGHT));
        documento.add(logos);

        // 6. Encabezado
        documento.add(centrado("TECNOLÓGICO NACIONAL DE MÉXICO", INSTITUCION, 0, 0));
        documento.add(centrado("Instituto Tecnológico de Chilpancingo", PLANTEL, 0, 14));
        documento.add(centrado("otorga la presente", TEXTO, 0, 2));
        documento.add(centrado("CONSTANCIA", TITULO, 0, 6));
        documento.add(centrado("a:", TEXTO, 0, 4));

        // 7. Nombre del participante y su numero de control (o RFC)
        documento.add(centrado(participante.getNombre() + " " + participante.getApellidos(), NOMBRE, 0, 2));
        if (participante.getNumeroControl() != null && !participante.getNumeroControl().isBlank()) {
            documento.add(centrado("Número de control / RFC: " + participante.getNumeroControl(), DATO, 0, 12));
        }

        // 8. Texto con los datos del evento
        String texto = "por su participación en el evento «" + evento.getTitulo() + "»"
                + (evento.getCategoria() != null ? ", de la categoría " + evento.getCategoria().getNombre() : "")
                + ", realizado en " + evento.getEspacio().getNombre() + " " + describirFechas(agenda)
                + ", de " + agenda.getHoraInicio() + " a " + agenda.getHoraFin() + " horas, con asistencia a "
                + describirAsistencia(diasAsistidos, agenda.getTotalDias());
        Paragraph descripcion = centrado(texto, TEXTO, 0, 14);
        descripcion.setIndentationLeft(40);
        descripcion.setIndentationRight(40);
        documento.add(descripcion);

        // 9. Lugar y fecha de emision
        documento.add(centrado("Chilpancingo de los Bravo, Guerrero, a "
                + constancia.getFechaEmision().toLocalDate().format(FECHA_LARGA) + ".", TEXTO, 0, 34));

        // 10. Firma de la directora
        documento.add(centrado("______________________________", TEXTO, 0, 0));
        documento.add(centrado("Directora", FIRMA, 2, 0));
        documento.add(centrado("Instituto Tecnológico de Chilpancingo", DATO, 0, 14));

        // 11. Pie con el folio, para poder verificar la constancia
        documento.add(centrado("Folio: " + constancia.getFolioUnico() + "   |   Generada por EventoITCH", PIE, 0, 0));

        // 12. Al cerrar el documento se terminan de escribir los bytes del PDF
        documento.close();
        return salida.toByteArray();
    }

    // ===================== REPORTES =====================
    private static final Font ENCABEZADO = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, Font.NORMAL, Color.WHITE);
    private static final Font CELDA = FontFactory.getFont(FontFactory.HELVETICA, 10, Font.NORMAL, Color.BLACK);

    /**
     * Arma el PDF de un reporte: logos, titulo, filtros y una tabla con los datos.
     * Hoja carta ACOSTADA para que quepan todas las columnas
     */
    public static byte[] generarReporte(Reporte reporte) {
        ByteArrayOutputStream salida = new ByteArrayOutputStream();
        Document documento = new Document(PageSize.LETTER.rotate(), 40, 40, 30, 30);
        PdfWriter.getInstance(documento, salida);
        documento.addTitle("Reporte " + reporte.getId());
        documento.addAuthor("EventoITCH");
        documento.open();

        // Logos (igual que en la constancia)
        PdfPTable logos = new PdfPTable(2);
        logos.setWidthPercentage(100);
        logos.addCell(celdaLogo("/static/images/logo-tecnm.png", Element.ALIGN_LEFT));
        logos.addCell(celdaLogo("/static/images/logo-itch.png", Element.ALIGN_RIGHT));
        documento.add(logos);

        documento.add(centrado("Instituto Tecnológico de Chilpancingo", PLANTEL, 0, 4));
        documento.add(centrado("REPORTE: " + reporte.getTipoReporte().name().replace("_", " "), INSTITUCION, 0, 4));
        documento.add(centrado(reporte.getParametrosFiltro(), DATO, 0, 2));
        documento.add(centrado("Generado el " + reporte.getFechaGeneracion().toLocalDate().format(FECHA_LARGA)
                + " por " + reporte.getUsuario().getNombre() + " " + reporte.getUsuario().getApellidos(), DATO, 0, 12));

        // Tabla: una columna por cada encabezado. La fila de encabezados va en azul con letra blanca
        String[] encabezados = reporte.getEncabezados();
        PdfPTable tabla = new PdfPTable(encabezados.length);
        tabla.setWidthPercentage(100);
        for (String encabezado : encabezados) {
            PdfPCell celda = new PdfPCell(new Phrase(encabezado, ENCABEZADO));
            celda.setBackgroundColor(AZUL);
            celda.setPadding(5);
            tabla.addCell(celda);
        }
        for (String[] fila : reporte.getFilas()) {
            for (String dato : fila) {
                PdfPCell celda = new PdfPCell(new Phrase(dato, CELDA));
                celda.setPadding(4);
                tabla.addCell(celda);
            }
        }
        if (reporte.getFilas().isEmpty()) {
            PdfPCell vacia = new PdfPCell(new Phrase("No hay eventos en ese rango de fechas", CELDA));
            vacia.setColspan(encabezados.length);
            tabla.addCell(vacia);
        }
        documento.add(tabla);

        documento.add(centrado("Generado por EventoITCH", PIE, 14, 0));
        documento.close();
        return salida.toByteArray();
    }

    // Celda sin borde con un logo de la carpeta static/images del proyecto.
    // Si el logo no se pudo leer, la celda queda vacia y la constancia se genera sin el
    private static PdfPCell celdaLogo(String ruta, int alineacion) {
        PdfPCell celda = new PdfPCell();
        celda.setBorder(PdfPCell.NO_BORDER);
        try {
            URL rutaLogo = GeneradorPdf.class.getResource(ruta);
            Image logo = Image.getInstance(rutaLogo);
            logo.scaleToFit(75, 75);
            logo.setAlignment(alineacion);
            celda.addElement(logo);
        } catch (Exception e) {
            System.out.println("No se pudo agregar el logo " + ruta + ": " + e.getMessage());
        }
        return celda;
    }

    // Arma un parrafo centrado con espacio antes y despues
    private static Paragraph centrado(String texto, Font fuente, float espacioAntes, float espacioDespues) {
        Paragraph parrafo = new Paragraph(new Phrase(texto, fuente));
        parrafo.setAlignment(Element.ALIGN_CENTER);
        parrafo.setSpacingBefore(espacioAntes);
        parrafo.setSpacingAfter(espacioDespues);
        return parrafo;
    }

    // "el 10 de diciembre de 2026", "del 10 al 13 de diciembre de 2026"
    // o "del 28 de noviembre de 2026 al 2 de diciembre de 2026"
    private static String describirFechas(Agenda agenda) {
        LocalDate inicio = agenda.getFechaInicio();
        LocalDate fin = agenda.getFechaFin();
        if (inicio.equals(fin)) {
            return "el " + inicio.format(FECHA_LARGA);
        }
        if (inicio.getMonth() == fin.getMonth() && inicio.getYear() == fin.getYear()) {
            return "del " + inicio.getDayOfMonth() + " al " + fin.format(FECHA_LARGA);
        }
        return "del " + inicio.format(FECHA_LARGA) + " al " + fin.format(FECHA_LARGA);
    }

    // "su único día." / "los 4 días del evento." / "3 de los 4 días del evento."
    // (el organizador puede pedir menos del 100% de asistencia, asi que no siempre fueron todos los dias)
    private static String describirAsistencia(long diasAsistidos, long totalDias) {
        if (totalDias == 1) {
            return "su único día.";
        }
        if (diasAsistidos >= totalDias) {
            return "los " + totalDias + " días del evento.";
        }
        return diasAsistidos + " de los " + totalDias + " días del evento.";
    }
}
