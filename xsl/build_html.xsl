<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
    xmlns:hcmc="http://hcmc.uvic.ca/ns"
    exclude-result-prefixes="#all"
    xpath-default-namespace="http://www.w3.org/1999/xhtml"
    xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">
    <xd:doc scope="stylesheet">
        <xd:desc>
            <xd:p><xd:b>Created on:</xd:b> Aug 31, 2023</xd:p>
            <xd:p><xd:b>Author:</xd:b> mholmes</xd:p>
            <xd:p>This is a replacement for the original build process that
            generated a half-assed site from an old Jekyll collection. This
            builds a website from discrete content documents.</xd:p>
            <xd:p>This file runs on itself and loads the resources it needs.</xd:p>
        </xd:desc>
    </xd:doc>
    
    <xd:doc>
        <xd:desc>Project title</xd:desc>
    </xd:doc>
    <xsl:variable name="projTitle" as="xs:string" select="'The Endings Project'"/>
    
    <xd:doc>
        <xd:desc>We need to put the build date in the footer.</xd:desc>
    </xd:doc>
    <xsl:variable name="today" as="xs:string" select="format-date(current-date(), '[Y0001]-[M01]-[D01]')"/>
   
    <xd:doc>
        <xd:desc>Output is HTML.</xd:desc>
    </xd:doc>
    <xsl:output method="xhtml" html-version="5" indent="yes" encoding="UTF-8" normalization-form="NFC" 
        omit-xml-declaration="yes" include-content-type="no"/>
    
    <xd:doc>
        <xd:desc>Mostly this is an identity transform.</xd:desc>
    </xd:doc>
    <xsl:mode on-no-match="shallow-copy"/>
    
    <xd:doc>
        <xd:desc>Where are we?</xd:desc>
    </xd:doc>
    <xsl:param name="projDir" as="xs:string" select="'../'"/>
    
    <xd:doc>
        <xd:desc>Content page location.</xd:desc>
    </xd:doc>
    <xsl:param name="contentDir" as="xs:string" select="concat($projDir, 'pages/')"/>
    
    <xd:doc>
        <xd:desc>Site output location.</xd:desc>
    </xd:doc>
    <xsl:param name="outputDir" as="xs:string" select="concat($projDir, 'products/')"/>
    
    <xd:doc>
        <xd:desc>Template location.</xd:desc>
    </xd:doc>
    <xsl:param name="templateDir" as="xs:string" select="concat($projDir, 'site_templates/')"/>
    
    <xd:doc>
        <xd:desc>Main template used for all the pages.</xd:desc>
    </xd:doc>
    <xsl:param name="mainTemplate" as="document-node()" select="doc($templateDir || 'html_template.html')"/>
    
    <xd:doc>
        <xd:desc>The actual content docs.</xd:desc>
    </xd:doc>
    <xsl:param name="contentDocs" as="document-node()*" select="collection($contentDir || '?select=*.xml;recurse=yes')"/>
    
    <xd:doc>
        <xd:desc>The latest git revision.</xd:desc>
    </xd:doc>
    <xsl:param name="gitRev" as="xs:string" select="normalize-space(unparsed-text($projDir || 'GITREV'))"/>
    <xd:doc>
        <xd:desc>Location of the translations kept in separate files.</xd:desc>
    </xd:doc>
    <xsl:param name="i18nDir" as="xs:string" select="concat($projDir, 'i18n/')"/>
    <xd:doc>
        <xd:desc>Languages whose translations are kept under i18n/.</xd:desc>
    </xd:doc>
    <xsl:param name="i18nLangs" as="xs:string*" select="('ja')"/>
    <xd:doc>
        <xd:desc>All site languages, in the order shown in the language switcher.</xd:desc>
    </xd:doc>
    <xsl:variable name="siteLangs" as="xs:string*" select="('en', 'fr', $i18nLangs)"/>
    
    <xd:doc>
        <xd:desc>Root template kicks off everything.</xd:desc>
    </xd:doc>
    <xsl:template match="/">
        <xsl:message expand-text="yes">Processing {count($contentDocs)} content pages...</xsl:message>
        <xsl:variable name="i18nTemplate" as="document-node()"
            select="hcmc:addTranslations($mainTemplate, '_template')"/>
        <xsl:for-each select="$contentDocs">
            <xsl:variable name="currDocId" as="xs:string" select="xs:string(body/@id)"/>
            <xsl:variable name="currDoc" as="document-node()"
                select="hcmc:addTranslations(., $currDocId)"/>
            <xsl:message expand-text="yes">Processing {$currDocId}...</xsl:message>
            <xsl:apply-templates select="$i18nTemplate/html">
                <xsl:with-param name="currDoc" as="document-node()" select="$currDoc" tunnel="yes"/>
                <xsl:with-param name="currDocId" as="xs:string" select="$currDocId" tunnel="yes"/>
            </xsl:apply-templates>
        </xsl:for-each>
    </xsl:template>
    
    <xd:doc>
        <xd:desc>Template matching the root html element.</xd:desc>
        <xd:param name="currDoc" as="document-node()">The source doc being built into an output page.</xd:param>
        <xd:param name="currDocId" as="xs:string">The id of the current document from its body element.</xd:param>
    </xd:doc>
    <xsl:template match="html">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:param name="currDocId" as="xs:string" tunnel="yes"/>
        <xsl:message expand-text="yes">Creating {$outputDir}{$currDocId}.html...</xsl:message>
        <xsl:result-document href="{$outputDir}{$currDocId}.html">
            <xsl:copy>
                <xsl:apply-templates select="@*|node()"/>
            </xsl:copy>
        </xsl:result-document>
    </xsl:template>
    
    <!-- *********** HEADER TEMPLATES *********************** -->
    <xd:doc>
        <xd:desc>The output page title comes from the content.</xd:desc>
    </xd:doc>
    <xsl:template match="head/title">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:copy>
            <xsl:sequence select="$projTitle || ': '"/>
            <xsl:value-of select="string-join($currDoc//h1, ' | ')"/>
        </xsl:copy>
    </xsl:template>
    
    <xd:doc>
        <xd:desc>Configure the metadata tag for the canonical location.</xd:desc>
    </xd:doc>
    <xsl:template match="link[@rel='canonical']">
        <xsl:param name="currDocId" as="xs:string" tunnel="yes"/>
        <xsl:copy>
            <xsl:copy-of select="@*[not(local-name() = 'href')]"/>
            <xsl:attribute name="href" select="$currDocId || '.html'"/>
        </xsl:copy>
    </xsl:template>
    
    <xd:doc>
        <xd:desc>Configure the metadata tag for the page title.</xd:desc>
    </xd:doc>
    <xsl:template match="meta[@property='og:title']">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:copy>
            <xsl:copy-of select="@*[not(local-name() = 'content')]"/>
            <xsl:attribute name="content" select="$projTitle || ': ' || string-join($currDoc//h1, ' | ')"/>
        </xsl:copy>
    </xsl:template>
    
    
    <!-- *********** NAV TEMPLATES *********************** -->
    <xd:doc>
        <xd:desc>Mark the currently-selected page in the menu.</xd:desc>
    </xd:doc>
    <xsl:template match="nav/descendant::a">
        <xsl:param name="currDocId" as="xs:string" tunnel="yes"/>
        <xsl:variable name="currDocLink" as="xs:string" select="$currDocId || '.html'"/>
        <xsl:choose>
            <xsl:when test="@href = $currDocLink">
                <xsl:copy>
                    <xsl:attribute name="class" select="'current-page'"/>
                    <xsl:apply-templates select="@* | node()"/>
                </xsl:copy>
            </xsl:when>
            <xsl:otherwise>
                <xsl:next-match/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    
    
    <!-- *********** LANG TEMPLATES *********************** -->
    <xd:doc>
        <xd:desc>The language switcher offers only the languages actually
        present in the page content. If there is only English, don't bother
        with the language switcher.</xd:desc>
    </xd:doc>
    <xsl:template match="aside">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:variable name="pageLangs" as="xs:string*"
            select="$siteLangs[. = $currDoc//main/descendant::*/@lang]"/>
        <xsl:if test="count($pageLangs) gt 1">
            <xsl:copy>
                <xsl:apply-templates select="@*"/>
                <xsl:for-each select="$pageLangs">
                    <span><input type="radio" name="viewLang" id="{.}" value="{.}"/><label for="{.}"><xsl:value-of select="."/></label></span>
                </xsl:for-each>
            </xsl:copy>
        </xsl:if>
    </xsl:template>

    <!-- *********** TRANSLATION TEMPLATES *********************** -->

    <xd:doc>
        <xd:desc>Adds the translations kept in separate files under i18n/
            (i18n/[lang]/[page id].xml) to a page or to the site template.
            Each English element (lang="en") whose normalized text matches the
            src of a translation unit gets a sibling copy with lang="[lang]"
            holding the translated content. Elements with no text (e.g. images
            only) are copied unchanged. Mismatches are reported, so that a change
            to the English text shows up as a translation needing an update.</xd:desc>
        <xd:param name="doc">The page or template.</xd:param>
        <xd:param name="pageId">The page id, or '_template' for the template.</xd:param>
    </xd:doc>
    <xsl:function name="hcmc:addTranslations" as="document-node()">
        <xsl:param name="doc" as="document-node()"/>
        <xsl:param name="pageId" as="xs:string"/>
        <xsl:variable name="tFiles" as="document-node()*"
            select="for $l in $i18nLangs, $f in ($i18nDir || $l || '/' || $pageId || '.xml')
                    return (if (doc-available($f)) then doc($f) else ())"/>
        <xsl:choose>
            <xsl:when test="empty($tFiles)">
                <xsl:sequence select="$doc"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:for-each select="$tFiles">
                    <xsl:variable name="tFile" select="."/>
                    <xsl:variable name="enKeys" as="xs:string*"
                        select="$doc//body//*[@lang='en'] ! hcmc:i18nKey(.)"/>
                    <xsl:for-each select="$tFile//unit[not(hcmc:i18nKey(src) = $enKeys)]">
                        <xsl:message expand-text="yes">[i18n {$tFile/translations/@lang}] {$pageId}: this translation no longer matches any English text, please update it: "{hcmc:i18nKey(src)}"</xsl:message>
                    </xsl:for-each>
                    <xsl:for-each select="$doc//body//*[@lang='en'][hcmc:i18nKey(.) != ''][not(hcmc:i18nKey(.) = $tFile//unit/src ! hcmc:i18nKey(.))]">
                        <xsl:message expand-text="yes">[i18n {$tFile/translations/@lang}] {$pageId}: not yet translated (English is shown instead): "{hcmc:i18nKey(.)}"</xsl:message>
                    </xsl:for-each>
                </xsl:for-each>
                <xsl:document>
                    <xsl:apply-templates select="$doc/node()" mode="i18n">
                        <xsl:with-param name="tFiles" as="document-node()*" select="$tFiles" tunnel="yes"/>
                    </xsl:apply-templates>
                </xsl:document>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <xd:doc>
        <xd:desc>The key used to match an English element with a translation
        unit: its text, with all whitespace (including non-breaking spaces)
        collapsed.</xd:desc>
        <xd:param name="el">The English element or the unit's src.</xd:param>
    </xd:doc>
    <xsl:function name="hcmc:i18nKey" as="xs:string">
        <xsl:param name="el" as="node()"/>
        <xsl:sequence select="normalize-space(replace(string($el), '\p{Zs}', ' '))"/>
    </xsl:function>

    <xsl:mode name="i18n" on-no-match="shallow-copy"/>

    <xd:doc>
        <xd:desc>An English element: copy it, then add one translated copy
        per translation file. Untranslated text falls back to English.</xd:desc>
        <xd:param name="tFiles">The translation files for this page.</xd:param>
    </xd:doc>
    <xsl:template match="body//*[@lang='en']" mode="i18n">
        <xsl:param name="tFiles" as="document-node()*" tunnel="yes"/>
        <xsl:variable name="en" select="."/>
        <xsl:variable name="key" as="xs:string" select="hcmc:i18nKey(.)"/>
        <xsl:copy-of select="."/>
        <xsl:for-each select="$tFiles">
            <xsl:variable name="unit" select="(.//unit[hcmc:i18nKey(src) = $key])[1]"/>
            <xsl:element name="{local-name($en)}" namespace="{namespace-uri($en)}">
                <xsl:copy-of select="$en/@*[not(local-name() = 'lang')]"/>
                <xsl:attribute name="lang" select="translations/@lang"/>
                <xsl:sequence select="if ($unit) then $unit/tgt/node() else $en/node()"/>
            </xsl:element>
        </xsl:for-each>
    </xsl:template>
    
    <!-- *********** MAIN TEMPLATES *********************** -->
    
    <xd:doc>
        <xd:desc>This is where we complete the page header.</xd:desc>
    </xd:doc>
    <xsl:template match="h1">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:sequence select="$currDoc//h1"/>
    </xsl:template>
    
    <xd:doc>
        <xd:desc>This is where we complete the page subheader.</xd:desc>
    </xd:doc>
    <xsl:template match="h2">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:sequence select="$currDoc//h2"/>
    </xsl:template>
    
    <xd:doc>
        <xd:desc>This is where we inject the current document content into the page.</xd:desc>
    </xd:doc>
    <xsl:template match="main">
        <xsl:param name="currDoc" as="document-node()" tunnel="yes"/>
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            <xsl:apply-templates select="$currDoc//main/node()"/>
        </xsl:copy>
    </xsl:template>
    
    
    
    <!-- *********** FOOTER TEMPLATES *********************** -->
    
    <xd:doc>
        <xd:desc>We need to inject the build date.</xd:desc>
    </xd:doc>
    <xsl:template match="span[@class='build-date']">
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            <xsl:sequence select="$today"/>
            <xsl:sequence select="'rev.'"/>
            <xsl:sequence select="$gitRev"/>
        </xsl:copy>
    </xsl:template>
    
    
    <!-- *********** ATTRIBUTE TEMPLATES *********************** -->
    
    <xd:doc>
        <xd:desc>Put the current doc id on the root element.</xd:desc>
    </xd:doc>
    <xsl:template match="html/@id">
        <xsl:param name="currDocId" as="xs:string" tunnel="yes"/>
        <xsl:attribute name="id" select="$currDocId"/>
    </xsl:template>
    
</xsl:stylesheet>