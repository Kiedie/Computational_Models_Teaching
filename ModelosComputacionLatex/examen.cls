% Provee una nueva clase de documento basado en "article" para realizar exámenes
%
% Paquetes requeridos:
%   inputenc, geometry, fancyhdr, lastpage, ifthen, graphicx, eso-pic, dashrule, verbatim
%   ifmtarg, setspace
%
% Clase de documento: examen
%     Fichero de configuración con datos de asignatura: configuracion.min
%     Marca de agua: aguaugr / aguadecsai
%     Otras opciones del tipo "article"
%
% Ejemplos:
%     \documentclass[10pt,a4paper,configuracion,aguaugr]{examen}
%         Los datos de la asignatura se encuentran en el fichero configuracion.min
%
%     \documentclass[12pt,a5paper,aguadecsai]{examen}
%         Los datos de la asignatura se deben incluir antes de \begin{document}
%         en el fichero .tex, por ejemplo:
%           \setasignatura{Metodología de la Programación}
%           \settitulacion{Grado en Ingeniería Informática}
%           \setcurso{1º}
%           \setanno{2011/12}
%           \setfecha{1 de Septiembre de 2012}
%
% Entornos:
%   Pregunta{Titulo}{Duracion}
%   CodigoFuente
%   ListaItems
%   ListaItemsNum
%
% Commands:
%   Instrucciones{i}{d}
%     Muestra normas de examen estándares si el primer parámetro vale "i"
%     Muestra normas de examen personalizadas si el primer parámetro vale "p"
%     Muestra tiempo de examen si segundo parámetro es distinto de "0"
%     Ejemplos:   \Instrucciones{i}{2.5}
%                 \Instrucciones{i}{0}
%                 \Instrucciones{}{2.5}
%                 \Instrucciones{p}{0}
%                 \Instrucciones{p}{2:30}
%     En caso de usar normas de examen personalizadas hay que indicar cuáles son así:
%         \setnormaspersonalizadas{
%             \item Norma 1.
%             \item Norma 2.
%             \item Norma 3.
%             \item Norma 4.
%         }
%     Se pueden poner tantas normas como se considere oportuno
%
% Por hacer:
%   Número de página opcional (sólo si hay más de una)
%   Usar fuente garamond ???
%

%\ProvidesClass{examen}[2/2/2011 v1.0]

\ProvidesClass{examen}[4/9/2014 v1.1]

\NeedsTeXFormat{LaTeX2e}

%% Uso de letra DejaVu por defecto
%\usepackage[T1]{fontenc}
%\usepackage{dejavu}
%%\usepackage[utf8]{inputenc}
%%\usepackage[spanish]{babel}

%% ----------------- Tipos de fuente globales al documento
\renewcommand{\rmdefault}{cmss}
%\renewcommand{\rmdefault}{ptm}
%\renewcommand{\rmdefault}{cmr}       % Tipo Roman
\renewcommand{\sfdefault}{cmss}      % Tipo Serif
\renewcommand{\ttdefault}{cmtt}      % Espaciado fijo (ej: courier)

% ----------------- Codificación de caracteres UTF-8
\RequirePackage[utf8]{inputenc}
%\RequirePackage[T1]{fontenc}

% Pasar opciones desde \documentclass o bien leerlas desde fichero
\DeclareOption*{
    \InputIfFileExists
        {\CurrentOption.min}
        {}
        {\PassOptionsToClass{\CurrentOption}{article}}
}


\def\@asignatura{}
\newcommand{\setasignatura}[1]{\def\@asignatura{#1}}
\newcommand{\show@asignatura}{\@asignatura}

\def\@titulacion{}
\newcommand{\settitulacion}[1]{\def\@titulacion{#1}}
\newcommand{\show@titulacion}{\@titulacion}

\def\@curso{}
\newcommand{\setcurso}[1]{\def\@curso{#1}}
\newcommand{\show@curso}{\@curso}

\def\@anno{}
\newcommand{\setanno}[1]{\def\@anno{#1}}
\newcommand{\show@anno}{\@anno}

\def\@fecha{}
\newcommand{\setfecha}[1]{\def\@fecha{#1}}
\newcommand{\show@fecha}{\@fecha}

\def\@normaspersonalizadas{}
\newcommand{\setnormaspersonalizadas}[1]{\def\@normaspersonalizadas{#1}}
\newcommand{\show@normaspersonalizadas}{\@normaspersonalizadas}

% Procesar opciones
\ProcessOptions \relax

% Carga de paquetes
\LoadClass{article}

% Sin indentación en primera línea
\setlength{\parindent}{0pt}

% ----------------- Tamaño de página
\RequirePackage[headheight=2.0cm,
                left=1cm,right=1cm,top=3cm,bottom=1.5cm,
                headsep=0.4cm,footskip=0.7cm]{geometry}

% ----------------- Cabecera y pié de página
\RequirePackage{fancyhdr}
\RequirePackage{lastpage}

% Primera página especial
\fancypagestyle{firstpage}{%
    \fancyhf{}
    %\renewcommand{\headrulewidth}{0.7pt}
    \renewcommand{\footrulewidth}{0.4pt}
}

%\parindent 0pt
\newlength{\cajacentro}
%\setlength{\cajacentro}{0.975\textwidth}
\setlength{\cajacentro}{\textwidth}
\addtolength{\cajacentro}{-8pt}
\addtolength{\cajacentro}{-100pt}

% Separación entre párrafos
\parskip=4pt

\RequirePackage{ifthen}

% Para modificar interlineado
\RequirePackage{setspace}

% Siguientes páginas
\fancypagestyle{followingpage}{%
    \fancyhf{} % clear all six fields
    \fancyhead[LO]{
                      \parbox{8cm}{\includegraphics[height=1.5cm]{ugr}}
    				  \hfill
					  \parbox[c][50pt][c]{9.5cm}
					  {\fontsize{10pt}{0}
					  	\setstretch{1.3}  % Interlineado
 	                      \bfseries\linespread{0.9}\selectfont
	                      \begin{center}
	                      \show@asignatura ~ (\show@anno) \\
	                      \show@curso ~ \show@titulacion \\
	                      \show@fecha
	                      \end{center}
                      }
    				  \hfill
					  \parbox{1.2cm}{\includegraphics[height=1.5cm]{decsai.png}}
                     }
    \fancyfoot[RO]{\footnotesize\linespread{0.9}\selectfont
                      Pág. \thepage / \pageref{LastPage}}
    \renewcommand{\footrulewidth}{0.4pt}
}

\pagestyle{followingpage}

% ----------------- Marca de agua

\RequirePackage{graphicx}

\RequirePackage{eso-pic} % este es el paquete que pone la imagen de fondo (marca de agua)

% Definición de commando para situar marca de agua en esquina inferior derecha
\newcommand\AtPageLowerRight[1]{
  \AtPageUpperLeft{\put(\LenToUnit{0.15\paperwidth},\LenToUnit{-0.95\paperheight}){#1}}
}

\newcommand\BackgroundPictureUGR{%
    \AtPageLowerRight{
        \includegraphics[height=\textheight,%
                         keepaspectratio]{ugr_agua.png}%
     }
}

\newcommand\BackgroundPictureDECSAI{%
    \AtPageLowerRight{
        \includegraphics[height=\textheight,%
                         keepaspectratio]{decsai_agua.png}%
     }
}

\DeclareOption{aguadecsai}{
\AddToShipoutPicture{\BackgroundPictureDECSAI}
}

\DeclareOption{aguaugr}{
\AddToShipoutPicture{\BackgroundPictureUGR}
}

% Procesar opciones
\ProcessOptions \relax


% ----------------- Entorno de pregunta
\RequirePackage{dashrule}    % Para dibujar rayas punteadas
\newcounter{Pregunta}     % Contador de preguntas
\setcounter{Pregunta}{0}  % Inicializar contador
\renewcommand{\thePregunta}{\arabic{Pregunta}}

\newenvironment{Pregunta}[2]
  {
   \refstepcounter{Pregunta}   % Avanzar contador
   {
    \parindent 0pt
    \bf
    \hdashrule[0pt][c]{\textwidth}{0.1pt}{2pt}
    \hspace*{0.1cm}
    \large{$\triangleleft$ Ejercicio {\thePregunta} $\triangleright$} \normalsize
    \hspace*{0.2cm}
    \textsc{#1}
    \hfill
    \ifthenelse{\equal{#2}{0}}
        {}
        {\ifthenelse{\equal{#2}{1}}
            {[1 punto]}
            {[#2 puntos]}
        }
    \newline
  }
  \vspace*{-2ex}

  }

% ----------------- Entorno de código fuente
\RequirePackage{verbatim}
\newenvironment{CodigoFuente}
    { \small \linespread{0.8} \vspace*{-8pt} \verbatim }
	{ \endverbatim \vspace*{-6pt} }
		
% ----------------- Entorno de lista de items
\newenvironment{ListaItems}
	{ \begin{itemize}
	  \parskip=0pt
      \itemsep=0pt
      \vspace*{-8pt}}
    { \end{itemize} \vspace*{-6pt} }

% ----------------- Entorno de lista de items con número
\newenvironment{ListaItemsNum}
	{ \begin{enumerate}
      \parskip=0pt	
      \itemsep=0pt
      \vspace*{-8pt}}
    { \end{enumerate} \vspace*{-6pt} }

% ----------------- Instrucciones de examen y duración
\newcommand{\listanormas}{
   \begin{itemize}
	\parskip=0pt
    \itemsep=0pt
%  	\item Tenga en cuenta que no está permitido copiar.
  	\item El único material permitido durante la realización del examen es un bolígrafo azul o negro.
  	\item Debe disponer de un documento oficial que acredite su identidad a disposición del profesor.
  	\item No olvide escribir su nombre completo y grupo en todos y cada uno de los folios que entregue.
   \end{itemize}
}

\newcommand{\listanormaspersonal}{
   \begin{itemize}
	\parskip=0pt
    \itemsep=0pt
    {\show@normaspersonalizadas}
   \end{itemize}
}

\newcommand{\ttduracion}[1]{
  \ifthenelse{\equal{#1}{1}}
             {1 hora}
             {#1 horas}
}

\newcommand{\Instrucciones}[2]{
  {
  \fontsize{9pt}{0}
    %\vspace*{-4ex}
    \vspace*{-2ex}
    \parindent 0pt
    \bf
    \ifthenelse{\equal{#1}{i}}
      {Normas para la realización del examen:}
      {\ifthenelse{\equal{#1}{p}}
        {Normas para la realización del examen:}
        {}
      }
    \ifthenelse{\equal{#2}{0}}
      {}
      {   \hfill Duración: \ttduracion{#2}}
    \ifthenelse{\equal{#1}{i}}
      {%\vspace*{-1ex}
       { \listanormas }}
      {\ifthenelse{\equal{#1}{p}}
        {\listanormaspersonal}
        {}}
  }
    \vspace*{-1ex}
}


% ----------------- Insertar separaciones de párrafos
\newcommand{\Separacion}[0] {
\vspace*{5pt}
}
