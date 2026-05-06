program ej4;
type
  reg_flor = record
     nombre: String[45];
     codigo: integer;
  end;
  
  tArchFlores = file of reg_flor;
  
procedure leerFlor(var f: reg_flor);
begin
  write('Ingrese el codigo de la flor: ');
  readln(f.codigo);
  if (f.codigo <> -1) then begin
     write('Nombre de la flor: ');
     readln(f.nombre);
  end;
end;

procedure crearArchivo(var arc: tArchFlores);
var
  f: reg_flor;
begin
  assign(arc, 'flores.dat');
  rewrite(arc);
  f.codigo := 0; 
  f.nombre := 'cabecera';
  write(arc, f);
  leerFlor(f);
  while (f.codigo <> -1) do begin
     write(arc, f);
     leerFlor(f);
  end;
  close(arc);
end;

procedure agregarFlor(var a: tArchFlores; nombre: string; codigo: integer);
var
  cabecera, libre, f: reg_flor;
  pos: integer;
begin
  reset(a);
  read(a, cabecera);
  f.nombre:= nombre;
  f.codigo:= codigo;
  if (cabecera.codigo < 0) and (not EOF(a)) then begin
     pos:= cabecera.codigo * -1;
     seek(a, pos);
     read(a, libre);
     seek(a, filePos(a)-1);
	 write(a, f);
	 seek(a, 0);
	 cabecera.codigo:= libre.codigo;
	 write(a, cabecera);
  end
  else begin
    seek(a, filesize(a));
    write(a, f);
  end;
  close(a);
end;

procedure listarFlores(var a: tArchFlores);
var
  f: reg_flor;
begin
  reset(a);
  while (not EOF(a)) do begin
     read(a, f);
     if (f.codigo > 0) then
        writeln('Codigo de la flor: ', f.codigo, ' Nombre: ', f.nombre);
  end;
  close(a);
end;

procedure eliminarFlor(var a: tArchFlores; flor: reg_flor);
var
  cabecera, f: reg_flor;
  pos: integer;
  encontre: boolean;
begin
  reset(a);
  read(a, cabecera);
  encontre:= false;
  while (not EOF(a)) and (not encontre) do begin
     read(a, f);
     pos:= filePos(a) - 1;
     if (f.codigo = flor.codigo) then
        encontre:= true;
  end;
  if (encontre = true) then begin
     f.codigo:= cabecera.codigo;
	 seek(a, pos);
     write(a, f);
	 cabecera.codigo:= -pos;
	 seek(a, 0);
	 write(a, cabecera);
     writeln('Flor eliminada correctamente');
  end 
  else
     writeln('No se encontro una flor con ese codigo.');
  close(a);
end;

procedure menu(var arc: tArchFlores);
var
  nombre: string;
  codigo, opcion: integer;
  f: reg_flor;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Agregar una flor');
  writeln('3 - Listar flores');
  writeln('4 - Eliminar una flor');
  writeln('5 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 5) do begin
     case opcion of
         1: crearArchivo(arc);
         2: begin
             writeln('Ingrese un nombre de flor: '); 
			 readln(nombre);
			 writeln('Ingrese el código de la flor: '); 
			 readln(codigo);
			 agregarFlor(arc, nombre, codigo);
            end;
         3: listarFlores(arc);
         4: begin
			 write('Ingrese el codigo de la flor a eliminar: ');
			 readln(f.codigo);
             eliminarFlor(arc, f);
            end;
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opcion: ');
     writeln('1 - Crear archivo');
	 writeln('2 - Agregar una flor');
	 writeln('3 - Listar flores');
	 writeln('4 - Eliminar una flor');
	 writeln('5 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end; 

var
  arc: tArchFlores;
begin
  menu(arc);
end.
