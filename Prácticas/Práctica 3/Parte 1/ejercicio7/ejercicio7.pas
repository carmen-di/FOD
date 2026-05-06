program ej7;
type
  distribucion = record
     nombre: string;
     anio: integer;
     version: real;
     cantDesa: integer;
     descripcion: string;
  end;
  
  archivo = file of distribucion;

procedure leerDistribucion(var d: distribucion);
begin
  write('Ingrese el nombre de la distribucion: ');
  readln(d.nombre);
  if (d.nombre <> 'fin') then begin
     write('Año de lanzamiento: ');
     readln(d.anio);
     write('Numero de version de kernel: ');
     readln(d.version);
     write('Cantidad de desarrolladores: ');
     readln(d.cantDesa);
     write('Descripcion: ');
     readln(d.descripcion);
     writeln();
  end;
end;

procedure crearArchivo(var arc: archivo);
var
  d: distribucion;
begin
  assign(arc, 'distribuciones');
  rewrite(arc);
  d.cantDesa:= 0;
  write(arc, d);
  leerDistribucion(d);
  while (d.nombre <> 'fin') do begin
     write(arc, d);
     leerDistribucion(d);
  end;
  close(arc);
end;

// inciso a)
function buscarDistribucion(var arc: archivo; nombre: string): integer;
var
  d: distribucion;
  encontre: boolean;
  pos: integer;
begin
  encontre:= false;
  reset(arc);
  while (not EOF(arc) and (not encontre)) do begin
     pos:= filepos(arc) - 1;
     read(arc, d);
     if (d.cantDesa > 0) and (d.nombre = nombre) then // solo considero registros NO borrados
        encontre := true;
  end;
  if (encontre) then
     buscarDistribucion:= pos
  else
     buscarDistribucion:= -1;
  close(arc);
end;

// inciso b)
procedure altaDistribucion(var arc: archivo; d: distribucion);
var
  cabecera, libre: distribucion;
  pos: integer;
begin
  if (buscarDistribucion(arc, d.nombre) <> -1) then
     writeln('Esta distribución ya existe')
  else begin
     reset(arc);
     read(arc, cabecera);
     if (cabecera.cantDesa = 0) then begin
        seek(arc, filesize(arc));  // agrego al final
        write(arc, d);
     end
     else begin
        pos:= cabecera.cantDesa * -1; // Hay espacio libre → reutilizo
        seek(arc, pos);
        read(arc, libre); // leo el siguiente libre
        seek(arc, pos);
        write(arc, d); // escribo el nuevo dato 
        cabecera.cantDesa:= libre.cantDesa; // actualizo cabecera
        seek(arc, 0);
        write(arc, cabecera);
     end;
     writeln('Alta realizada correctamente');
     close(arc);
  end;
end;

// inciso c)
procedure bajaDistribucion(var arc: archivo; nombre: string);
var
  pos: integer;
  cabecera, d: distribucion;
begin
  pos:= buscarDistribucion(arc, nombre);
  if (pos = -1) then
     writeln('No exites esa distribucion')
  else begin
     reset(arc);
     read(arc, cabecera);
     seek(arc, pos); // Ir al registro a eliminar
     read(arc, d);
     d.cantDesa:= cabecera.cantDesa; // Enlazar en lista invertida: cantDesa apunta a la cabecera
     seek(arc, pos);
     write(arc, d);
     cabecera.cantDesa:= -pos; // Actualizo cabecera con el nuevo espacio libre
     seek(arc, 0);
     write(arc, cabecera);
     writeln('Baja realizada correctamente');
  end;
  close(arc);
end;

procedure menu(var arc: archivo);
var
  opcion: integer;
  d: distribucion;
  nombre: string;
begin
  writeln('Selecciones una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Alta de distribucion');
  writeln('3 - Baja de distribucion');
  writeln('4 - Buscar distribucion');
  writeln('5 - Salir');
  readln(opcion);
  while (opcion <> 5) do begin
    case opcion of
      1: crearArchivo(arc);
      2: begin
           leerDistribucion(d);
           altaDistribucion(arc, d);
         end;
      3: begin
           writeln('Ingrese el nombre de la distribucion a eliminar: ');
           readln(nombre);
           bajaDistribucion(arc, nombre);
         end;
      4: begin
           writeln('Ingrese el nombre de la distribucion a buscar: ');
           readln(nombre);
           if (buscarDistribucion(arc, nombre) <> -1) then
              writeln('La distribucion existe')
           else
              writeln('No existe');
         end;
    else
      writeln('Opcion invalida');
    end;
    writeln;
    writeln('1 - Crear archivo');
    writeln('2 - Alta de distribucion');
    writeln('3 - Baja de distribucion');
    writeln('4 - Buscar distribucion');
    writeln('5 - Salir');
    readln(opcion);
  end;
end;

var 
  arc: archivo;
begin
  menu(arc);
end.
