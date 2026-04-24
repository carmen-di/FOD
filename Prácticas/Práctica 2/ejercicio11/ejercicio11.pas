program ej11;
const
  valoralto = 999;
type
  empleado = record
     departamento: integer;
     division: integer;
     numero: integer;
     categoria : integer;
	 cantHoras : integer;
  end;
  
  archivo = file of empleado;
  
  vector = array[1..15] of real;
  
procedure crearArchivo(var arc: archivo);
var
  txt: text;
  e: empleado;
  nombre: string;
begin
  assign(txt, 'empleados.txt');
  reset(txt);
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc, nombre);
  rewrite(arc);
  while (not EOF(txt)) do begin
     with e do begin
        readln(txt, departamento, division, numero, categoria, cantHoras);
        write(arc, e);
     end;
  end;
  writeln('Archivo binario creado');
  close(txt);
  close(arc);
end;

procedure cargarVector(var v: vector);
var
  txt: text;
  categoria: integer;
  monto: real;
begin
  assign(txt, 'valores.txt');
  reset(txt);
  while(not EOF(txt)) do begin
     read(txt, categoria, monto);
     v[categoria]:= monto;
  end;
  close(txt);
end;

procedure leer(var arc: archivo; var dato: empleado);
begin
  if (not EOF(arc)) then
     read(arc, dato)
  else
     dato.departamento:= valoralto;
end;

procedure procesar(var arc: archivo; v: vector);
var
  e: empleado;
  depActual, divActual, empActual: integer;
  totalHsEmp, totalHsDiv, totalHsDep: integer;
  montoEmp, montoDiv, montoDep: real;
begin
  reset(arc);
  leer(arc, e);
  while (e.departamento <> valoralto) do begin
     writeln('-----------------------------------');
     writeln('Departamento: ', e.departamento);
     depActual:= e.departamento;
     totalHsDep:= 0;
     montoDep:= 0;
     while (depActual = e.departamento) do begin
         writeln('  Division: ', e.division);
         divActual:= e.division;
         totalHsDiv:= 0;
		 montoDiv:= 0;
		 writeln('  Numero de Empleado   Total de Hs.   Importe a cobrar');
		 while (e.departamento = depActual) and (e.division = divActual) do begin
		     empActual:= e.numero;
		     totalHsEmp:= 0;
		     while (e.departamento = depActual) and (e.division = divActual) and (e.numero = empActual) do begin
		         totalHsEmp:= totalHsEmp + e.cantHoras;
				 leer(arc, e);
             end;
             montoEmp := totalHsEmp * v[e.categoria];
             writeln('  ', empActual:8, totalHsEmp:8, montoEmp:12:2);
             totalHsDiv:= totalHsDiv + totalHsEmp;
			 montoDiv:= montoDiv + montoEmp;
         end;
         writeln('  Total horas division: ', totalHsDiv);
         writeln('  Monto total division: ', montoDiv:0:2);
         writeln;
         totalHsDep:= totalHsDep + totalHsDiv;
         montoDep:= montoDep + montoDiv;
     end;
     writeln('Total horas departamento: ', totalHsDep);
     writeln('Monto total departamento: ', montoDep:0:2);
     writeln;
  end;
  close(arc);
end;

var
  arc: archivo;
  vec: vector;
begin
  crearArchivo(arc);
  cargarVector(vec);
  procesar(arc, vec);
end.
