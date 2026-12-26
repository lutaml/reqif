# frozen_string_literal: true

require "spec_helper"

RSpec.describe Reqif::Datatypes do
  let(:datatypes_xml) do
    <<~XML
      <DATATYPES xmlns="http://www.omg.org/spec/ReqIF/20110401/reqif.xsd">
        <DATATYPE-DEFINITION-BOOLEAN IDENTIFIER="dt-bool" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Boolean Type"/>
        <DATATYPE-DEFINITION-DATE IDENTIFIER="dt-date" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Date Type"/>
        <DATATYPE-DEFINITION-ENUMERATION IDENTIFIER="dt-enum" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Enumeration Type">
          <SPECIFIED-VALUES>
            <ENUM-VALUE IDENTIFIER="ev1" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="High">
              <PROPERTIES>
                <EMBEDDED-VALUE KEY="0" OTHER-CONTENT="high"/>
              </PROPERTIES>
            </ENUM-VALUE>
            <ENUM-VALUE IDENTIFIER="ev2" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Low">
              <PROPERTIES>
                <EMBEDDED-VALUE KEY="1" OTHER-CONTENT="low"/>
              </PROPERTIES>
            </ENUM-VALUE>
          </SPECIFIED-VALUES>
        </DATATYPE-DEFINITION-ENUMERATION>
        <DATATYPE-DEFINITION-INTEGER IDENTIFIER="dt2" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Integer Type" MAX="100" MIN="0"/>
        <DATATYPE-DEFINITION-REAL IDENTIFIER="dt-real" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="Real Type" ACCURACY="2" MAX="99.99" MIN="-99.99"/>
        <DATATYPE-DEFINITION-STRING IDENTIFIER="dt1" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="String Type" MAX-LENGTH="255"/>
        <DATATYPE-DEFINITION-XHTML IDENTIFIER="dt-xhtml" LAST-CHANGE="2023-10-26T12:00:00Z" LONG-NAME="XHTML Type"/>
      </DATATYPES>
    XML
  end

  let(:datatypes) { described_class.from_xml(datatypes_xml) }

  describe "data type definitions" do
    it "parses boolean data type" do
      boolean_type = datatypes.datatype_definition_boolean.first
      expect(boolean_type.identifier).to eq("dt-bool")
      expect(boolean_type.long_name).to eq("Boolean Type")
    end

    it "parses date data type" do
      date_type = datatypes.datatype_definition_date.first
      expect(date_type.identifier).to eq("dt-date")
      expect(date_type.long_name).to eq("Date Type")
    end

    it "parses enumeration data type" do
      enum_type = datatypes.datatype_definition_enumeration.first
      expect(enum_type.identifier).to eq("dt-enum")
      expect(enum_type.long_name).to eq("Enumeration Type")

      values = enum_type.specified_values.enum_value
      expect(values.map(&:identifier)).to eq(%w[ev1 ev2])
      expect(values.map(&:long_name)).to eq(%w[High Low])
    end

    it "parses integer data type" do
      integer_type = datatypes.datatype_definition_integer.first
      expect(integer_type.identifier).to eq("dt2")
      expect(integer_type.long_name).to eq("Integer Type")
      expect(integer_type.max).to eq(100)
      expect(integer_type.min).to eq(0)
    end

    it "parses real data type" do
      real_type = datatypes.datatype_definition_real.first
      expect(real_type.identifier).to eq("dt-real")
      expect(real_type.long_name).to eq("Real Type")
      expect(real_type.accuracy).to eq(2)
      expect(real_type.max).to eq(BigDecimal("99.99"))
      expect(real_type.min).to eq(BigDecimal("-99.99"))
    end

    it "parses string data type" do
      string_type = datatypes.datatype_definition_string.first
      expect(string_type.identifier).to eq("dt1")
      expect(string_type.long_name).to eq("String Type")
      expect(string_type.max_length).to eq(255)
    end

    it "parses xhtml data type" do
      xhtml_type = datatypes.datatype_definition_xhtml.first
      expect(xhtml_type.identifier).to eq("dt-xhtml")
      expect(xhtml_type.long_name).to eq("XHTML Type")
    end
  end

  it "round-trips every data type definition" do
    generated = datatypes.to_xml(pretty: true, declaration: true,
                                 encoding: "utf-8")
    expect(generated).to be_xml_equivalent_to(datatypes_xml)
  end
end
