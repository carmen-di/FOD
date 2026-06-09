program parcial;
const
  valoralto = 9999;
type
  str30 = string[30];
  presentacion = record
     codArtista: integer;
     nomArtista: str30;
     anio: integer;
     codEvento: integer;
     nomEvento: str30;
     cantLikes: longInt; 
     cantDislikes: longInt;
     puntaje: real;
  end;
  
  archivo = file of presentacion;

procedure leer(var arc: archivo; var dato: presentacion);
begin
  if (not EOF(arc)) then
     read(arc, dato)
  else
     dato.anio:= valoralto;
end;

procedure informe(var arc: archivo);
var
  p, act: presentacion;
  anios, cantPAnio, cantPTotal: integer;
  puntajeMin: real; 
  nombreArtista: str30; 
  dislikesMax: longInt;
begin 
  reset(arc);
  leer(arc, p);
  anios:= 0;
  cantPTotal:= 0;
  writeln('Resumen de menor influencia por evento.');
  while (p.anio <> valoralto) do begin
     act.anio:= p.anio;
     writeln('Año: ', p.anio);
     anios:= anios + 1;
     cantPAnio:= 0;
     while (act.anio = p.anio) do begin
         act.codEvento:= p.codEvento;
         act.nomEvento:= p.nomEvento;
         puntajeMin:= valoralto; 
         dislikesMax:= -1;
         writeln('Evento: ', act.nomEvento, ' (Código: ', act.codEvento, ')');
         while (act.anio = p.anio) and (act.codEvento = p.codEvento) do begin
             act.codArtista:= p.codArtista;
             act.nomArtista:= p.nomArtista;
             act.cantLikes:= 0; 
             act.cantDislikes:= 0; 
             act.puntaje:= 0;
			 writeln('Artista: ', act.nomArtista, ' (Código: ', act.codArtista, ')');
			 while (act.anio = p.anio) and (act.codEvento = p.codEvento) and (act.codArtista = p.codArtista) do begin
			     act.cantLikes:= act.cantLikes + p.cantLikes;
			     act.cantDislikes:= act.cantDislikes + p.cantDislikes; 
			     act.puntaje:= act.puntaje + p.puntaje;
			     cantPAnio:= cantPAnio + 1;
			     leer(arc, p);
			 end;
			 if (act.puntaje < puntajeMin) or ((act.puntaje = puntajeMin) and (act.cantDislikes > dislikesMax)) then begin 
			     puntajeMin:= act.puntaje; 
			     dislikesMax:= act.cantDislikes; 
			     nombreArtista:= act.nomArtista; 
			 end;
			 writeln('Likes totales: ', act.cantLikes); 
			 writeln('Dislikes totales: ', act.cantDislikes); 
			 writeln('Diferencia: ', (act.cantLikes - act.cantDislikes)); 
			 writeln('Puntaje total del jurado: ', act.puntaje);
	     end;
	     writeln('El artista ', nombreArtista, ' fue el menos influyente de ', act.nomEvento, ' del año ', act.anio, '.');
	 end;
	 writeln('Durante el año ', act.anio, ' se registraron ', cantPAnio, ' de presentaciones de artistas.');
     cantPTotal:= cantPAnio + cantPTotal;
  end;
  if (anios > 0) then 
     writeln('El promedio total de presentaciones por año es de: ', (cantPTotal / anios):0:2, ' presentaciones.')
  else 
     writeln('No se registraron presentaciones.'); 
  close(arc);
end;

var
  arc: archivo;
begin
  assign(arc, 'ArchivoPresentaciones.dat');
  informe(arc);
end.
