program ej7;
type
  novela = record
     codigo: integer;
     nombre: string;
     genero: string;
     precio: real;
  end;
  
  archivo = file of novela;

procedure crearArchivo(var arc: archivo);
var
  nombre: string;
  arc_texto: text;
  n: novela;
begin
  assign(arc_texto, 'novelas.txt');
  reset(arc_texto);
  write('Ingrese nombre del archivo binario: ');
  readln(nombre);
  assign(arc, nombre);
  rewrite(arc);
  while (not EOF(arc_texto)) do begin
     with n do begin
        readln(arc_texto, codigo, precio, genero);
        readln(arc_texto, nombre);
        write(arc, n);
     end;
  end;
  writeln('Archivo binario cargado');
  close(arc);
  close(arc_texto);
end;

// inciso b)

procedure leerNovela(var n : novela);
begin
  write('Ingrese el codigo de la novela: ');
  readln(n.codigo);
  if (n.codigo <> 0) then begin
     write('Nombre: ');
     readln(n.nombre);
     write('Genero: ');
     readln(n.genero);
     write('Precio: ');
     readln(n.precio); 
  end;
end;

procedure agregarNovelas(var arc: archivo);
var
  n: novela;
begin
  reset(arc);
  leerNovela(n);
  seek(arc, fileSize(arc));
  while(n.codigo <> 0) do begin
     write(arc, n);
     leerNovela(n);
  end;
  close(arc);
end;

procedure modificarNovela(var arc: archivo);
var
  n: novela;
  codigo: integer;
  encontre: boolean;
begin
  reset(arc);
  writeln('Ingrese el codigo de la novela: ');
  readln(codigo);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, n);
     if (n.codigo = codigo) then begin
       encontre:= true;
       write('Ingrese el nuevo nombre: ');
	   readln(n.nombre);
	   write('Nuevo genero: ');
       readln(n.genero);
       write('Nuevo precio: ');
       readln(n.precio);
       seek(arc, filePos(arc) - 1);
       write(arc, n);
     end;
  end;
  if (encontre) then
     writeln('La novela se modifico correctamente')
  else
     writeln('No se encontro una novela con ese codigo');
  close(arc);
end;

procedure menu(var arc: archivo);
var
  opcion: integer;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Agregar una novela');
  writeln('3 - Modificar una novela');
  writeln('4 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 4) do begin
     case opcion of
         1: crearArchivo(arc);
         2: agregarNovelas(arc);
         3: modificarNovela(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Crear archivo');
     writeln('2 - Agregar una novela');
     writeln('3 - Modificar una novela');
     writeln('4 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end; 

var
  arc_novelas: archivo;
begin
  menu(arc_novelas);
end.
