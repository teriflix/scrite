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

#ifndef CHARACTERREPORT_H
#define CHARACTERREPORT_H

#include "abstractreportgenerator.h"

class CharacterReport : public AbstractReportGenerator
{
    Q_OBJECT
    // clang-format off
    Q_CLASSINFO("Title", "Character Report")
    Q_CLASSINFO("Description", "Generate a report with dialogues and notes for one or more selected characters.")
    Q_CLASSINFO("Icon", ":/icons/reports/character_report.png")
    // clang-format on

public:
    Q_INVOKABLE explicit CharacterReport(QObject *parent = nullptr);
    ~CharacterReport() override;

    bool requiresConfiguration() const override { return true; }

    // clang-format off
    Q_CLASSINFO("characterNames_FieldGroup", "Characters")
    Q_CLASSINFO("characterNames_FieldLabel", "Characters to include in the report")
    Q_CLASSINFO("characterNames_FieldEditor", "MultipleCharacterNameSelector")
    Q_CLASSINFO("characterNames_IsPersistent", "false")
    Q_PROPERTY(QStringList characterNames
               READ characterNames
               WRITE setCharacterNames
               NOTIFY characterNamesChanged)
    // clang-format on
    void setCharacterNames(const QStringList &val);
    QStringList characterNames() const { return m_characterNames; }
    Q_SIGNAL void characterNamesChanged();

    // clang-format off
    Q_CLASSINFO("includeSceneHeadings_FieldGroup", "Characters")
    Q_CLASSINFO("includeSceneHeadings_FieldLabel", "Include scene headings")
    Q_CLASSINFO("includeSceneHeadings_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeSceneHeadings
               READ isIncludeSceneHeadings
               WRITE setIncludeSceneHeadings
               NOTIFY includeSceneHeadingsChanged)
    // clang-format on
    void setIncludeSceneHeadings(bool val);
    bool isIncludeSceneHeadings() const { return m_includeSceneHeadings; }
    Q_SIGNAL void includeSceneHeadingsChanged();

    // clang-format off
    Q_CLASSINFO("includeDialogues_FieldGroup", "Characters")
    Q_CLASSINFO("includeDialogues_FieldLabel", "Include dialogues")
    Q_CLASSINFO("includeDialogues_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeDialogues
               READ isIncludeDialogues
               WRITE setIncludeDialogues
               NOTIFY includeDialoguesChanged)
    // clang-format on
    void setIncludeDialogues(bool val);
    bool isIncludeDialogues() const { return m_includeDialogues; }
    Q_SIGNAL void includeDialoguesChanged();

    // clang-format off
    Q_CLASSINFO("alwaysIncludeOriginalVariation_FieldGroup", "Characters")
    Q_CLASSINFO("alwaysIncludeOriginalVariation_FieldLabel", "Always include original dialogue variation. (PDF Only)")
    Q_CLASSINFO("alwaysIncludeOriginalVariation_FieldEditor", "CheckBox")
    Q_PROPERTY(bool alwaysIncludeOriginalVariation
               READ isAlwaysIncludeOriginalVariation
               WRITE setAlwaysIncludeOriginalVariation
               NOTIFY alwaysIncludeOriginalVariationChanged)
    // clang-format on
    void setAlwaysIncludeOriginalVariation(bool val);
    bool isAlwaysIncludeOriginalVariation() const { return m_alwaysIncludeOriginalVariation; }
    Q_SIGNAL void alwaysIncludeOriginalVariationChanged();

    // clang-format off
    Q_CLASSINFO("includeNotes_FieldGroup", "Characters")
    Q_CLASSINFO("includeNotes_FieldLabel", "Include character notes")
    Q_CLASSINFO("includeNotes_FieldEditor", "CheckBox")
    Q_PROPERTY(bool includeNotes
               READ includeNotes
               WRITE setIncludeNotes
               NOTIFY includeNotesChanged)
    // clang-format on
    void setIncludeNotes(bool val);
    bool includeNotes() const { return m_includeNotes; }
    Q_SIGNAL void includeNotesChanged();

protected:
    // AbstractReportGenerator interface
    QString personalizedFileName(const QString &fileName) const override;
    bool doGenerate(QTextDocument *textDocument) override;

private:
    bool m_alwaysIncludeOriginalVariation = true;
    bool m_includeDialogues = true;
    bool m_includeNotes = false;
    bool m_includeSceneHeadings = true;

    QStringList m_characterNames;
};

#endif // CHARACTERREPORT_H
