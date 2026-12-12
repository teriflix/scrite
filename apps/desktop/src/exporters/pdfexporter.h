/****************************************************************************
**
** Copyright (C) 2020 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com,
**                            prashanth@vcreatelogic.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

#ifndef PDFEXPORTER_H
#define PDFEXPORTER_H

#include "abstracttextdocumentexporter.h"

class PdfExporter : public AbstractTextDocumentExporter
{
    Q_OBJECT
    // clang-format off
    Q_CLASSINFO("Format", "Screenplay/PDF")
    Q_CLASSINFO("NameFilters", "PDF (*.pdf)")
    Q_CLASSINFO("Description", "Exports the current screenplay to PDF format.")
    Q_CLASSINFO("Icon", ":/icons/exporter/pdf.png")
    Q_CLASSINFO("Keywords", "print")
    // clang-format on

public:
    Q_INVOKABLE explicit PdfExporter(QObject *parent = nullptr);
    ~PdfExporter() override;

    // clang-format off
    Q_CLASSINFO("generateTitlePage_FieldLabel", "Generate title page.")
    Q_CLASSINFO("generateTitlePage_FieldEditor", "CheckBox")
    Q_PROPERTY(bool generateTitlePage
               READ isGenerateTitlePage
               WRITE setGenerateTitlePage
               NOTIFY generateTitlePageChanged)
    // clang-format on
    void setGenerateTitlePage(bool val);
    bool isGenerateTitlePage() const { return m_generateTitlePage; }
    Q_SIGNAL void generateTitlePageChanged();

    // clang-format off
    Q_CLASSINFO("includeLogline_FieldLabel", "Include logline in title page.")
    Q_CLASSINFO("includeLogline_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeLogline
               READ isIncludeLogline
               WRITE setIncludeLogline
               NOTIFY includeLoglineChanged)
    // clang-format on
    void setIncludeLogline(bool val);
    bool isIncludeLogline() const override { return m_includeLogline; }
    Q_SIGNAL void includeLoglineChanged();

    // clang-format off
    Q_CLASSINFO("usePageBreaks_FieldLabel", "Use (MORE) and (CONT'D) breaks where appropriate. [May increase page count]")
    Q_CLASSINFO("usePageBreaks_FieldEditor", "CheckBox")
    Q_PROPERTY(bool usePageBreaks
               READ usePageBreaks
               WRITE setUsePageBreaks
               NOTIFY usePageBreaksChanged)
    // clang-format on
    void setUsePageBreaks(bool val);
    bool usePageBreaks() const override { return m_usePageBreaks; }
    Q_SIGNAL void usePageBreaksChanged();

    // clang-format off
    Q_CLASSINFO("includeSceneNumbers_FieldLabel", "Include scene numbers in the generated PDF.")
    Q_CLASSINFO("includeSceneNumbers_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeSceneNumbers
               READ isIncludeSceneNumbers
               WRITE setIncludeSceneNumbers
               NOTIFY includeSceneNumbersChanged)
    // clang-format on
    void setIncludeSceneNumbers(bool val);
    bool isIncludeSceneNumbers() const override { return m_includeSceneNumbers; }
    Q_SIGNAL void includeSceneNumbersChanged();

    // clang-format off
    Q_CLASSINFO("includeSceneIcons_FieldLabel", "Include scene icons in the generated PDF.")
    Q_CLASSINFO("includeSceneIcons_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeSceneIcons
               READ isIncludeSceneIcons
               WRITE setIncludeSceneIcons
               NOTIFY includeSceneIconsChanged)
    // clang-format on
    void setIncludeSceneIcons(bool val);
    bool isIncludeSceneIcons() const override { return m_includeSceneIcons; }
    Q_SIGNAL void includeSceneIconsChanged();

    // clang-format off
    Q_CLASSINFO("alwaysIncludeOriginalVariation_FieldLabel", "Always include original dialogue variation.")
    Q_CLASSINFO("alwaysIncludeOriginalVariation_FieldEditor", "CheckBox")
    Q_PROPERTY(bool alwaysIncludeOriginalVariation
               READ isAlwaysIncludeOriginalVariation
               WRITE setAlwaysIncludeOriginalVariation
               NOTIFY alwaysIncludeOriginalVariationChanged)
    // clang-format on
    void setAlwaysIncludeOriginalVariation(bool val);
    bool isAlwaysIncludeOriginalVariation() const override
    {
        return m_alwaysIncludeOriginalVariation;
    }
    Q_SIGNAL void alwaysIncludeOriginalVariationChanged();

    // clang-format off
    Q_CLASSINFO("printEachSceneOnANewPage_FieldLabel", "Print each scene on a new page.")
    Q_CLASSINFO("printEachSceneOnANewPage_FieldEditor", "CheckBox")
    Q_CLASSINFO("printEachSceneOnANewPage_FieldNote", "Automatically turned off if acts are included or printed on a new page.")
    Q_PROPERTY(bool printEachSceneOnANewPage
               READ isPrintEachSceneOnANewPage
               WRITE setPrintEachSceneOnANewPage
               NOTIFY printEachSceneOnANewPageChanged)
    // clang-format on
    void setPrintEachSceneOnANewPage(bool val);
    bool isPrintEachSceneOnANewPage() const override { return m_printEachSceneOnANewPage; }
    Q_SIGNAL void printEachSceneOnANewPageChanged();

    // clang-format off
    Q_CLASSINFO("printEachActOnANewPage_FieldLabel", "Print each act on a new page.")
    Q_CLASSINFO("printEachActOnANewPage_FieldEditor", "CheckBox")
    Q_CLASSINFO("printEachActOnANewPage_FieldNote", "Automatically includes act breaks in the generated PDF.")
    Q_PROPERTY(bool printEachActOnANewPage
               READ isPrintEachActOnANewPage
               WRITE setPrintEachActOnANewPage
               NOTIFY printEachActOnANewPageChanged)
    // clang-format on
    void setPrintEachActOnANewPage(bool val);
    bool isPrintEachActOnANewPage() const override { return m_printEachActOnANewPage; }
    Q_SIGNAL void printEachActOnANewPageChanged();

    // clang-format off
    Q_CLASSINFO("includeActBreaks_FieldLabel", "Include act breaks.")
    Q_CLASSINFO("includeActBreaks_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeActBreaks
               READ isIncludeActBreaks
               WRITE setIncludeActBreaks
               NOTIFY includeActBreaksChanged)
    // clang-format on
    void setIncludeActBreaks(bool val);
    bool isIncludeActBreaks() const override { return m_includeActBreaks; }
    Q_SIGNAL void includeActBreaksChanged();

    // clang-format off
    Q_CLASSINFO("watermark_FieldLabel", "Watermark text, if enabled.")
    Q_CLASSINFO("watermark_FieldEditor", "TextBox")
    Q_CLASSINFO("watermark_IsPersistent", "false")
    Q_CLASSINFO("watermark_Feature", "watermark")
    Q_PROPERTY(QString watermark
               READ watermark
               WRITE setWatermark
               NOTIFY watermarkChanged)
    // clang-format on
    void setWatermark(const QString &val);
    QString watermark() const { return m_watermark; }
    Q_SIGNAL void watermarkChanged();

    // clang-format off
    Q_CLASSINFO("comment_FieldLabel", "Comment text for use with header & footer.")
    Q_CLASSINFO("comment_FieldEditor", "TextBox")
    Q_CLASSINFO("comment_IsPersistent", "false")
    Q_PROPERTY(QString comment
               READ comment
               WRITE setComment
               NOTIFY commentChanged)
    // clang-format on
    void setComment(const QString &val);
    QString comment() const { return m_comment; }
    Q_SIGNAL void commentChanged();

    bool generateTitlePage() const override { return m_generateTitlePage; }
    bool canBundleFonts() const { return false; }
    bool isExportForPrintingPurpose() const override { return true; }

protected:
    bool doExport(QIODevice *device) override; // AbstractExporter interface
    QString fileNameExtension() const override { return QStringLiteral("pdf"); }

private:
    bool m_alwaysIncludeOriginalVariation = true;
    bool m_generateTitlePage = true;
    bool m_includeActBreaks = false;
    bool m_includeLogline = false;
    bool m_includeSceneIcons = true;
    bool m_includeSceneNumbers = true;
    bool m_printEachActOnANewPage = false;
    bool m_printEachSceneOnANewPage = false;
    bool m_usePageBreaks = true;

    QString m_comment;
    QString m_watermark;
};

#endif // PDFEXPORTER_H
