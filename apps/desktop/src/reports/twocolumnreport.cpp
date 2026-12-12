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

#include "twocolumnreport.h"

#include "scene.h"
#include "structure.h"
#include "screenplay.h"
#include "languageengine.h"
#include "scritedocument.h"
#include "screenplaytextdocument.h"

#include <QBrush>
#include <QTextTable>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QAbstractTextDocumentLayout>

TwoColumnReport::TwoColumnReport(QObject *parent) : AbstractReportGenerator(parent) { }

TwoColumnReport::~TwoColumnReport() { }

void TwoColumnReport::setLayout(Layout val)
{
    if (m_layout == val)
        return;

    m_layout = val;
    emit layoutChanged();
}

void TwoColumnReport::setLeftColumnWidth(qreal val)
{
    qreal val2 = qBound(0.2, val, 0.8);
    if (qFuzzyCompare(m_leftColumnWidth, val2))
        return;

    m_leftColumnWidth = val2;
    emit leftColumnWidthChanged();
}

void TwoColumnReport::setGenerateTitlePage(bool val)
{
    if (m_generateTitlePage == val)
        return;

    m_generateTitlePage = val;
    emit generateTitlePageChanged();
}

void TwoColumnReport::setIncludeLogline(bool val)
{
    if (m_includeLogline == val)
        return;

    m_includeLogline = val;
    emit includeLoglineChanged();
}

void TwoColumnReport::setIncludeSceneNumbers(bool val)
{
    if (m_includeSceneNumbers == val)
        return;

    m_includeSceneNumbers = val;
    emit includeSceneNumbersChanged();
}

void TwoColumnReport::setIncludeSceneIcons(bool val)
{
    if (m_includeSceneIcons == val)
        return;

    m_includeSceneIcons = val;
    emit includeSceneIconsChanged();
}

void TwoColumnReport::setPrintEachSceneOnANewPage(bool val)
{
    if (m_printEachSceneOnANewPage == val)
        return;

    m_printEachSceneOnANewPage = val;
    emit printEachSceneOnANewPageChanged();
}

void TwoColumnReport::setIgnorePageBreaks(bool val)
{
    if (m_ignorePageBreaks == val)
        return;

    m_ignorePageBreaks = val;
    emit ignorePageBreaksChanged();
}

void TwoColumnReport::setPreserveMarkupFormatting(bool val)
{
    if (m_preserveMarkupFormatting == val)
        return;

    m_preserveMarkupFormatting = val;
    emit preserveMarkupFormattingChanged();
}

void TwoColumnReport::setUseSingleFont(bool val)
{
    if (m_useSingleFont == val)
        return;

    m_useSingleFont = val;
    emit useSingleFontChanged();
}

void TwoColumnReport::setAlwaysIncludeOriginalVariation(bool val)
{
    if (m_alwaysIncludeOriginalVariation == val)
        return;

    m_alwaysIncludeOriginalVariation = val;
    emit alwaysIncludeOriginalVariationChanged();
}

void TwoColumnReport::setCharacterNames(const QStringList &val)
{
    if (m_characterNames == val)
        return;

    m_characterNames = val;
    emit characterNamesChanged();
}

void TwoColumnReport::setHighlightCharacterDialogues(bool val)
{
    if (m_highlightCharacterDialogues == val)
        return;

    m_highlightCharacterDialogues = val;
    emit highlightCharacterDialoguesChanged();
}

void TwoColumnReport::setSceneIndexes(const QList<int> &val)
{
    if (m_sceneIndexes == val)
        return;

    m_sceneIndexes = val;
    emit sceneIndexesChanged();
}

void TwoColumnReport::setEpisodeNumbers(const QList<int> &val)
{
    if (m_episodeNumbers == val)
        return;

    m_episodeNumbers = val;
    emit episodeNumbersChanged();
}

void TwoColumnReport::setTags(const QStringList &val)
{
    if (m_tags == val)
        return;

    m_tags = val;
    emit tagsChanged();
}

void TwoColumnReport::setKeywords(const QStringList &val)
{
    if (m_keywords == val)
        return;

    m_keywords = val;
    emit keywordsChanged();
}

bool TwoColumnReport::doGenerate(QTextDocument *document)
{
    QFont defaultFont = document->defaultFont();
    defaultFont.setPointSize(10);
    document->setDefaultFont(defaultFont);

    const ScriteDocument *scriteDocument = this->document();
    const Screenplay *screenplay = scriteDocument->screenplay();
    const ScreenplayFormat *format = scriteDocument->printFormat();

    const int nrProgressSteps =
            screenplay->elementCount() + 2; // one for title-page and another for writing to file
    const qreal progressStep = 1.0 / qreal(nrProgressSteps);
    this->progress()->setProgressStep(progressStep);

    const QMap<QString, QColor> dialogueColorMap = [=]() -> QMap<QString, QColor> {
        static const QList<QColor> highlightColorOptions(
                { QColor("#FFFF00"), QColor("#FFA500"), QColor("#FF69B4"), QColor("#00FF00"),
                  QColor("#00BFFF"), QColor("#DA70D6"), QColor("#FF4500"), QColor("#40E0D0"),
                  QColor("#C8A2C8"), QColor("#FFFFE0") });

        QMap<QString, QColor> ret;
        for (int i = 0; i < m_characterNames.size(); i++) {
            ret[m_characterNames.at(i)] =
                    highlightColorOptions.at(i % highlightColorOptions.size());
        }

        return ret;
    }();

    format->pageLayout()->configure(document);
    document->setIndentWidth(10);

    // This is done to avoid having the document relayout after every insert. That can make
    // PDF generation insanely slow.
    document->setLayoutEnabled(false);
    auto layoutSignalBlockGuard = qScopeGuard([=]() { document->setLayoutEnabled(true); });

    QTextCursor cursor(document);

    // Title Page
    if (this->format() == PdfFormat) {
        if (m_generateTitlePage) {
            ScreenplayTitlePageObjectInterface *tpoi =
                    document->findChild<ScreenplayTitlePageObjectInterface *>();
            if (tpoi == nullptr) {
                tpoi = new ScreenplayTitlePageObjectInterface(document);
                document->documentLayout()->registerHandler(
                        ScreenplayTitlePageObjectInterface::Kind, tpoi);
            }

            document->setProperty("#includeLoglineInTitlePage",
                                  m_includeLogline ? true : QVariant());

            QTextBlockFormat pageBreakFormat;
            pageBreakFormat.setPageBreakPolicy(QTextBlockFormat::PageBreak_AlwaysAfter);
            cursor.setBlockFormat(pageBreakFormat);

            QTextCharFormat titlePageFormat;
            titlePageFormat.setObjectType(ScreenplayTitlePageObjectInterface::Kind);
            titlePageFormat.setProperty(
                    ScreenplayTitlePageObjectInterface::ScreenplayProperty,
                    QVariant::fromValue<QObject *>(scriteDocument->screenplay()));
            titlePageFormat.setProperty(ScreenplayTitlePageObjectInterface::TitlePageIsCentered,
                                        true);
            cursor.insertText(QString(QChar::ObjectReplacementCharacter), titlePageFormat);
        }

        ScreenplayTextObjectInterface *toi = document->findChild<ScreenplayTextObjectInterface *>();
        if (toi == nullptr) {
            toi = new ScreenplayTextObjectInterface(document);
            document->documentLayout()->registerHandler(ScreenplayTextObjectInterface::Kind, toi);
        }
    }

    this->progress()->tick();

    auto elementCharFormat = [format, document](SceneElement::Type type,
                                                const QColor &bgColor =
                                                        Qt::transparent) -> QTextCharFormat {
        SceneElementFormat *eformat = format->elementFormat(type);

        QTextCharFormat format = eformat->createCharFormat();
        format.clearProperty(QTextFormat::FontPointSize);
        format.setFontFamilies({ document->defaultFont().family() });
        format.setFontPointSize(document->defaultFont().pointSize());
        if (bgColor.alpha() > 0)
            format.setBackground(QBrush(bgColor));

        switch (type) {
        case SceneElement::Heading:
            format.setFontCapitalization(QFont::AllUppercase);
            format.setFontWeight(QFont::Bold);
            break;
        case SceneElement::Shot:
        case SceneElement::Transition:
            format.setFontCapitalization(QFont::AllUppercase);
            break;
        case SceneElement::Character:
            format.setFontWeight(QFont::Bold);
            break;
        case SceneElement::Parenthetical:
            format.setFontItalic(true);
            break;
        default:
            break;
        }

        return format;
    };

    QTextTable *sceneTable = nullptr;
    int sceneCount = -1;
    int currentRow = 0;
    bool pageBreakAfterPreviousScene = false;
    // int nrElements = screenplay->elementCount();

    auto includeElementInReport = [=](const ScreenplayElement *element) -> bool {
        const Scene *scene = element ? element->scene() : nullptr;
        if (scene == nullptr)
            return false;

        if (!this->includeElementByEpisodeNumber(element))
            return false;

        if (!this->includeElementByTag(element))
            return false;

        if (!this->includeElementByKeyword(element))
            return false;

        if (!this->includeElementBySceneIndex(element))
            return false;

        if (!this->includeElementByCharacter(element))
            return false;

        return true;
    };

    for (int i = 0; i < screenplay->elementCount(); i++) {
        const ScreenplayElement *element = screenplay->elementAt(i);
        // this->progress()->setProgressText(
        //         QString("Processing %1 of %2 elements ...").arg(i + 1).arg(nrElements));
        this->progress()->tick();
        if (!includeElementInReport(element))
            continue;

        const Scene *scene = element->scene();
        ++sceneCount;

        enum Column { LeftColumn, RightColumn };

        QTextTableCellFormat cellFormat;
        cellFormat.setLeftPadding(5);
        cellFormat.setTopPadding(5);
        cellFormat.setRightPadding(5);
        cellFormat.setBottomPadding(5);

        int tightTopRow = -1;

        auto placeCursor = [&](Column col, bool atEnd = false) -> QTextCursor {
            QTextTableCell cell = sceneTable->cellAt(currentRow, col == LeftColumn ? 0 : 1);
            QTextTableCellFormat rowCellFormat = cellFormat;
            if (currentRow == tightTopRow)
                rowCellFormat.setTopPadding(0);
            cell.setFormat(rowCellFormat);
            return atEnd ? cell.lastCursorPosition() : cell.firstCursorPosition();
        };

        auto moveToNextRow = [&]() -> QTextCursor {
            sceneTable->appendRows(1);
            ++currentRow;

            QTextTableCell cell = sceneTable->cellAt(currentRow, 0);
            return cell.firstCursorPosition();
        };

        auto includeText = [=](QTextCursor &cursor, const QString &text,
                               const QVector<QTextLayout::FormatRange> &formats) {
            LanguageEngine::insertTextAtCursor(
                    cursor, text,
                    m_preserveMarkupFormatting ? formats : QVector<QTextLayout::FormatRange>(),
                    !m_useSingleFont);
        };

        // Create a two column table
        if (sceneTable == nullptr || m_printEachSceneOnANewPage) {
            QTextTableFormat sceneTableFormat;
            sceneTableFormat.setColumns(2);

            if (this->format() == PdfFormat) {
                const int lColWidth = qRound(m_leftColumnWidth * 100.0);
                const int rColWidth = 100 - lColWidth;
                sceneTableFormat.setColumnWidthConstraints(
                        { QTextLength(QTextLength::PercentageLength, lColWidth),
                          QTextLength(QTextLength::PercentageLength, rColWidth) });
            } else {
                const qreal pageWidth = document->pageSize().width();
                const QTextFrameFormat rootFrameFormat = document->rootFrame()->frameFormat();
                const qreal availableWidth = 0.8
                        * (pageWidth - rootFrameFormat.leftMargin()
                           - rootFrameFormat.rightMargin());
                const qreal lColWidth = availableWidth * m_leftColumnWidth;
                const qreal rColWidth = availableWidth - lColWidth;
                sceneTableFormat.setColumnWidthConstraints(
                        { QTextLength(QTextLength::FixedLength, lColWidth),
                          QTextLength(QTextLength::FixedLength, rColWidth) });
            }
            sceneTableFormat.setCellPadding(5);
            sceneTableFormat.setBorder(0);
            sceneTableFormat.setBorderBrush(Qt::NoBrush);
            sceneTableFormat.setBorderStyle(QTextFrameFormat::BorderStyle_None);
            if ((m_printEachSceneOnANewPage
                 || (!m_ignorePageBreaks && element->isPageBreakBefore()))
                && sceneCount > 0)
                sceneTableFormat.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysBefore);
            if (!m_ignorePageBreaks && element->isPageBreakAfter())
                sceneTableFormat.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysAfter);

            sceneTable = cursor.insertTable(1, 2, sceneTableFormat);

            currentRow = 0;

            // ODT writer ignores page breaks on tables, so we mark the table and have the marker
            // converted into a page break when the ODT content is polished. The marker goes into
            // the right cell, because the left cell's emptiness is checked while filling it.
            if (sceneCount > 0
                && (m_printEachSceneOnANewPage || pageBreakAfterPreviousScene
                    || (!m_ignorePageBreaks && element->isPageBreakBefore()))) {
                QTextCursor markerCursor = sceneTable->cellAt(0, 1).firstCursorPosition();
                this->insertPageBreakMarker(markerCursor);
            }
        }

        if (scene->heading()->isEnabled()) {
            cursor = placeCursor(m_layout == EverythingRight ? RightColumn : LeftColumn);

            if (m_includeSceneIcons && this->format() == PdfFormat) {
                QTextCharFormat sceneIconFormat;
                sceneIconFormat.setObjectType(ScreenplayTextObjectInterface::Kind);
                sceneIconFormat.setFont(format->elementFormat(SceneElement::Heading)->font());
                sceneIconFormat.setProperty(ScreenplayTextObjectInterface::TypeProperty,
                                            ScreenplayTextObjectInterface::SceneIconType);
                sceneIconFormat.setProperty(ScreenplayTextObjectInterface::DataProperty,
                                            scene->type());
                cursor.insertText(QString(QChar::ObjectReplacementCharacter), sceneIconFormat);
            }

            const QString sceneNumber =
                    m_includeSceneNumbers ? element->resolvedSceneNumber() : QString();
            if (this->format() == PdfFormat && !sceneNumber.isEmpty()) {
                QTextCharFormat sceneNumberFormat;
                sceneNumberFormat.setObjectType(ScreenplayTextObjectInterface::Kind);
                sceneNumberFormat.setFont(document->defaultFont());
                sceneNumberFormat.setProperty(ScreenplayTextObjectInterface::TypeProperty,
                                              ScreenplayTextObjectInterface::SceneNumberType);
                const QVariantList data = QVariantList()
                        << sceneNumber << scene->heading()->text()
                        << screenplay->indexOfElement(const_cast<ScreenplayElement *>(element));
                sceneNumberFormat.setProperty(ScreenplayTextObjectInterface::DataProperty, data);
                cursor.insertText(QString(QChar::ObjectReplacementCharacter), sceneNumberFormat);
            }

            const QString headingText =
                    ((sceneNumber.isEmpty() || this->format() == PdfFormat) ? QString()
                                                                            : (sceneNumber + ". "))
                    + scene->heading()->displayText();

            QTextCharFormat headingFormat = elementCharFormat(SceneElement::Heading);
            if (element->isOmitted())
                headingFormat.setFontStrikeOut(true);

            cursor.setCharFormat(headingFormat);
            includeText(cursor, headingText, QVector<QTextLayout::FormatRange>());

            if (!element->isOmitted())
                cursor = moveToNextRow();
        }

        const bool includeOriginal =
                m_alwaysIncludeOriginalVariation && this->format() == PdfFormat;
        const QColor originalColor(128, 128, 128);
        int runStart = -1;
        int runEnd = -1;
        int runPass = 0;
        QString runVariationName;

        auto needsOriginalVariation = [=](const SceneElement *sceneElement) {
            return includeOriginal && sceneElement->type() == SceneElement::Dialogue
                    && sceneElement->isOriginalVariationHidden();
        };

        auto beginRun = [&](int j) {
            if (runStart >= 0 || !includeOriginal
                || scene->elementAt(j)->type() != SceneElement::Character)
                return;

            int end = j + 1;
            QString variationName;
            while (end < scene->elementCount()) {
                const SceneElement *runElement = scene->elementAt(end);
                if (runElement->type() != SceneElement::Parenthetical
                    && runElement->type() != SceneElement::Dialogue)
                    break;

                if (variationName.isEmpty() && needsOriginalVariation(runElement)
                    && runElement->originalVariation().text() != runElement->text())
                    variationName = runElement->variationName();
                ++end;
            }

            if (!variationName.isEmpty()) {
                runStart = j;
                runEnd = end;
                runPass = 0;
                runVariationName = variationName;
            }
        };

        auto endRun = [&](int &j) {
            if (runStart >= 0 && j == runEnd - 1) {
                if (runPass == 0) {
                    runPass = 1;
                    j = runStart - 1;
                } else
                    runStart = -1;
            }
        };

        auto isOriginalPass = [&]() { return runStart >= 0 && runPass == 1; };

        auto runCharFormat = [&](SceneElement::Type type,
                                 const QColor &bgColor = Qt::transparent) -> QTextCharFormat {
            QTextCharFormat charFormat =
                    elementCharFormat(type, isOriginalPass() ? QColor(Qt::transparent) : bgColor);
            if (isOriginalPass())
                charFormat.setForeground(originalColor);
            return charFormat;
        };

        auto runChipFormat = [&]() -> QTextCharFormat {
            QTextCharFormat chipFormat;
            chipFormat.setObjectType(ScreenplayTextObjectInterface::Kind);
            chipFormat.setFont(document->defaultFont());
            chipFormat.setProperty(ScreenplayTextObjectInterface::TypeProperty,
                                   ScreenplayTextObjectInterface::VariationChipType);
            chipFormat.setProperty(ScreenplayTextObjectInterface::DataProperty,
                                   isOriginalPass() ? QString(SceneElementTextVariation::defaultName)
                                                    : runVariationName);
            return chipFormat;
        };

        auto placeLabelCursor = [&](Column col, bool atEnd = false) -> QTextCursor {
            QTextCursor labelCursor = placeCursor(col, atEnd);
            tightTopRow = currentRow + 1;

            QTextTableCellFormat labelCellFormat = cellFormat;
            labelCellFormat.setBottomPadding(0);

            QTextCharFormat emptyCharFormat;
            emptyCharFormat.setFontPointSize(document->defaultFont().pointSize() * 0.6);

            for (int c = 0; c < 2; c++) {
                QTextTableCell cell = sceneTable->cellAt(currentRow, c);
                cell.setFormat(labelCellFormat);
                if (c != (col == LeftColumn ? 0 : 1)) {
                    QTextCursor emptyCursor = cell.firstCursorPosition();
                    emptyCursor.setBlockCharFormat(emptyCharFormat);
                }
            }

            return labelCursor;
        };

        auto runText = [&](const SceneElement *sceneElement) -> QString {
            return isOriginalPass() && needsOriginalVariation(sceneElement)
                    ? sceneElement->originalVariation().text()
                    : sceneElement->formattedText();
        };

        auto runTextFormats =
                [&](const SceneElement *sceneElement) -> QVector<QTextLayout::FormatRange> {
            return isOriginalPass() && needsOriginalVariation(sceneElement)
                    ? sceneElement->originalVariation().textFormats()
                    : sceneElement->textFormats();
        };

        if (m_layout == EverythingRight || m_layout == EverythingLeft) {
            if (!element->isOmitted()) {
                QString currentCharacter;

                for (int j = 0; j < scene->elementCount(); j++) {
                    const SceneElement *sceneElement = scene->elementAt(j);

                    if (sceneElement->type() == SceneElement::Character)
                        currentCharacter =
                                sceneElement->formattedText().section('(', 0, 0).trimmed();
                    else if (QList<int>({ SceneElement::Action, SceneElement::Shot,
                                          SceneElement::Transition })
                                     .contains(sceneElement->type()))
                        currentCharacter.clear();

                    beginRun(j);
                    if (runStart >= 0 && j == runStart) {
                        if (j > 0 || runPass > 0)
                            cursor = moveToNextRow();
                        cursor = placeLabelCursor(
                                m_layout == EverythingRight ? RightColumn : LeftColumn, true);

                        QTextBlockFormat labelBlockFormat;
                        labelBlockFormat.setLeftMargin(document->pageSize().width() * 0.05);
                        cursor.mergeBlockFormat(labelBlockFormat);
                        cursor.insertText(QString(QChar::ObjectReplacementCharacter),
                                          runChipFormat());
                    }

                    const bool dialogueOrParenthetical =
                            QVector<SceneElement::Type>(
                                    { SceneElement::Parenthetical, SceneElement::Dialogue })
                                    .contains(sceneElement->type());
                    if (!dialogueOrParenthetical) {
                        if (j > 0 || runStart >= 0)
                            cursor = moveToNextRow();
                        cursor = placeCursor(m_layout == EverythingRight ? RightColumn : LeftColumn,
                                             true);
                    } else if (j > 0
                               && scene->elementAt(j - 1)->type() != SceneElement::Character) {
                        if (this->format() == PdfFormat)
                            cursor.insertBlock();
                        else
                            cursor.insertText(" ");
                    }

                    const QString suffix = sceneElement->type() == SceneElement::Character
                            ? QStringLiteral(": ")
                            : QString();
                    const QString text = runText(sceneElement) + suffix;
                    const QColor bgColor = !m_highlightCharacterDialogues
                                    || sceneElement->type() != SceneElement::Dialogue
                                    || currentCharacter.isEmpty() || m_characterNames.isEmpty()
                            ? Qt::transparent
                            : dialogueColorMap.value(currentCharacter, Qt::transparent);

                    if (dialogueOrParenthetical
                        || sceneElement->type() == SceneElement::Character) {
                        const qreal pageWidth = document->pageSize().width();
                        QTextBlockFormat format;
                        format.setLeftMargin(pageWidth * 0.05);
                        cursor.mergeBlockFormat(format);
                    }

                    cursor.setCharFormat(runCharFormat(sceneElement->type(), bgColor));
                    includeText(cursor, text, runTextFormats(sceneElement));

                    endRun(j);
                }
            }
        } else {
            if (!element->isOmitted()) {
                QString currentCharacter;

                for (int j = 0; j < scene->elementCount(); j++) {
                    const SceneElement *sceneElement = scene->elementAt(j);

                    if (sceneElement->type() == SceneElement::Character)
                        currentCharacter =
                                sceneElement->formattedText().section('(', 0, 0).trimmed();
                    else if (QList<int>({ SceneElement::Action, SceneElement::Shot,
                                          SceneElement::Transition })
                                     .contains(sceneElement->type()))
                        currentCharacter.clear();

                    beginRun(j);
                    if (runStart >= 0 && j == runStart) {
                        cursor = placeLabelCursor(LeftColumn);

                        const QTextCharFormat chipFormat = runChipFormat();
                        QTextBlockFormat labelBlockFormat;
                        labelBlockFormat.setAlignment(Qt::AlignRight);
                        labelBlockFormat.setRightMargin(ScreenplayTextObjectInterface::variationChipWidth(
                                document->defaultFont(),
                                chipFormat.property(ScreenplayTextObjectInterface::DataProperty)
                                        .toString()));
                        cursor.mergeBlockFormat(labelBlockFormat);
                        cursor.insertText(QString(QChar::ObjectReplacementCharacter), chipFormat);
                        cursor = moveToNextRow();
                    }

                    switch (sceneElement->type()) {
                    case SceneElement::Action:
                    case SceneElement::Transition:
                    case SceneElement::Shot: {
                        cursor = placeCursor(LeftColumn);
                        cursor.setCharFormat(elementCharFormat(sceneElement->type()));
                        includeText(cursor, sceneElement->formattedText(),
                                    sceneElement->textFormats());
                        cursor = moveToNextRow();
                    } break;
                    case SceneElement::Character:
                    case SceneElement::Parenthetical: {
                        cursor = placeCursor(LeftColumn, this->format() == PdfFormat);

                        const bool cellIsEmpty = cursor.block().text().isEmpty();

                        QTextBlockFormat format;
                        format.setAlignment(Qt::AlignRight);
                        if (sceneElement->type() == SceneElement::Parenthetical)
                            format.setLeftMargin(100);

                        if (cellIsEmpty)
                            cursor.mergeBlockFormat(format);
                        else if (this->format() == PdfFormat)
                            cursor.insertBlock(format);

                        const QString suffix = sceneElement->type() == SceneElement::Character
                                ? QStringLiteral(":")
                                : (cellIsEmpty || this->format() == PdfFormat
                                           ? QString()
                                           : QStringLiteral(", "));
                        cursor.setCharFormat(runCharFormat(sceneElement->type()));
                        includeText(cursor, runText(sceneElement) + suffix,
                                    runTextFormats(sceneElement));
                    } break;
                    case SceneElement::Dialogue: {
                        const QColor bgColor = !m_highlightCharacterDialogues
                                        || sceneElement->type() != SceneElement::Dialogue
                                        || currentCharacter.isEmpty() || m_characterNames.isEmpty()
                                ? Qt::transparent
                                : dialogueColorMap.value(currentCharacter, Qt::transparent);

                        cursor = placeCursor(RightColumn);
                        cursor.setCharFormat(runCharFormat(sceneElement->type(), bgColor));
                        includeText(cursor, runText(sceneElement), runTextFormats(sceneElement));
                        cursor = moveToNextRow();
                    } break;
                    default:
                        break;
                    }

                    endRun(j);
                }
            }
        }

        QTextFrame *rootFrame = document->rootFrame();
        cursor = rootFrame->lastCursorPosition();
        sceneTable = nullptr;
        pageBreakAfterPreviousScene = !m_ignorePageBreaks && element->isPageBreakAfter();
    }

    return true;
}

bool TwoColumnReport::includeElementByTag(const ScreenplayElement *element) const
{
    if (m_tags.isEmpty())
        return true;

    return Utils::SMath::doListsIntersect(element->scene()->groups(), m_tags);
}

bool TwoColumnReport::includeElementByKeyword(const ScreenplayElement *element) const
{
    if (m_keywords.isEmpty())
        return true;

    return Utils::SMath::doListsIntersect(element->scene()->tags(), m_keywords);
}

bool TwoColumnReport::includeElementByCharacter(const ScreenplayElement *element) const
{
    if (m_characterNames.isEmpty())
        return true;

    const Scene *scene = element->scene();
    const QStringList sceneCharacters = scene->characterNames();
    for (const QString &characterName : std::as_const(m_characterNames))
        if (sceneCharacters.contains(characterName))
            return true;

    return false;
}

bool TwoColumnReport::includeElementBySceneIndex(const ScreenplayElement *element) const
{
    if (m_sceneIndexes.isEmpty())
        return true;

    const int sceneIndex = element->elementIndex();
    return m_sceneIndexes.contains(sceneIndex);
}

bool TwoColumnReport::includeElementByEpisodeNumber(const ScreenplayElement *element) const
{
    if (m_episodeNumbers.isEmpty())
        return true;

    const Screenplay *screenplay = element->screenplay();
    if (screenplay->episodeCount() <= 0)
        return true;

    const int episodeNumber = element->episodeIndex() + 1;
    return (m_episodeNumbers.contains(episodeNumber));
}
