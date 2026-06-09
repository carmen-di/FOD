program ej1;
const
  valoralto = 9999;
type
  str30 = string[30];
  prestamo = record
     numsucursal: integer;
     dni: integer;
     numprestamo: integer;
     fecha: str30;
     monto: real;
  end;
  
  archivo = file of prestamo;
  
//function extraerAnio(......): .....; Se dispone
  
procedure leer(var arc: archivo; var dato: prestamo);
begin
  if (not EOF(arc)) then
     read(arc, dato)
  else
     dato.numsucursal:= valoralto;
end;

procedure generarInforme(var arc: archivo);
var
  txt : text; 
  p, act: prestamo;
  cantVentasEmp, cantVentasSuc, cantVentasEmpresa, cantVentasAnio, anioActual: integer;
  montoEmpleado, montoSucursal, montoEmpresa, montoAnio: real;
begin
  assign(arc, 'archivoDatos'); 
  assign(txt, 'informe.txt');
  rewrite(txt);
  reset(arc);
  leer(arc, p);
  cantVentasEmpresa:= 0;
  montoEmpresa:= 0;
  writeln(txt, 'Informe de ventas de la empresa');
  while (p.numsucursal <> valoralto) do begin
     act.numsucursal:= p.numsucursal;
     montoSucursal:= 0;
     cantVentasSuc:= 0;
     writeln(txt, 'Sucursal: ', act.numsucursal);
     while (act.numsucursal = p.numsucursal) do begin
        act.dni:= p.dni;
        montoEmpleado:= 0;
        cantVentasEmp:= 0;
        writeln(txt, 'Empleado: DNI ', act.dni);
        while (act.numsucursal = p.numsucursal) and (act.dni = p.dni) do begin
           anioActual:= extraerAnio(p.fecha);
           cantVentasAnio:=0; 
           montoAnio:=0;
           while ((act.numsucursal = p.numsucursal) and (act.dni = p.dni) and (anioActual = extraerAnio(p.fecha))) do begin
              cantVentasAnio:= cantVentasAnio + 1;
              montoAnio:= montoAnio + p.monto;
			  leer(arc, p);
		   end;
		   writeln(txt, 'Año: ', anioActual, 'Cantidad de ventas: ', cantVentasAnio, ' Monto venta: ', montoAnio);
		   montoEmpleado:= montoEmpleado + montoAnio;
           cantVentasEmp:= cantVentasEmp + cantVentasAnio;
        end;
        writeln(txt, 'Totales:   Ventas: ', cantVentasEmp, ' Monto: ', montoEmpleado);
        montoSucursal:= montoSucursal + montoEmpleado;
        cantVentasSuc:= cantVentasSuc + cantVentasEmp;
     end;
     writeln(txt, 'Cantidad total de ventas sucursal: ', cantVentasSuc); 
     writeln(txt, 'Monto total vendido por sucursal: ', montoSucursal);
     cantVentasEmpresa:= cantVentasEmpresa + cantVentasSuc;
     montoEmpresa:= montoEmpresa + montoSucursal;
  end;
  writeln(txt, 'Cantidad de ventas de la empresa: ', cantVentasEmpresa);
  writeln(txt, 'Monto total vendido por la empresa: ', montoEmpresa); 
  close(arc);
  close(txt);
end;
