#!/usr/bin/env bash

# Simple contact manager using a Bash associative array (name -> phone)
# Contacts are stored in contacts.txt as CSV lines: Name,Phone

declare -A contacts

function read_file(){
    # If the contacts file doesn't exist, nothing to read
    if [[ ! -f "contacts.txt" ]]; then
        return
    fi

    # Read CSV lines of the form: name,phone
    while IFS=',' read -r name pnum; do
        # Skip empty lines
        if [[ -z "${name// /}" ]]; then
            continue
        fi

        # Trim whitespace around fields
        name=$(echo "$name" | xargs)
        pnum=$(echo "$pnum" | xargs)

        # Update the contacts associative array with the contacts from the file
        # Use the contact name as the key and the phone number as the value
        contacts["$name"]="$pnum"
    done < "contacts.txt"
}

function add_contact() {
    local name="$1"
    local phone="$2"

    # When adding a new contact use the regex from the README to validate that it is a phone number
    # Regex: ###-###-####
    if [[ $phone =~ ^[0-9]{3}\-[0-9]{3}\-[0-9]{4}$ ]]; then
        # assign the phone number to the key
        contacts["$name"]="$phone"
        echo "Added/Updated contact: $name -> $phone"
    else
        echo -e "Invalid phone number $phone"
    fi
}

function del_contact() {
    local name="$1"
    # Remove a contact from the contacts list
    if [[ -v contacts["$name"] ]]; then
        unset 'contacts["'"$name"'"]'
        echo "Deleted contact: $name"
    else
        echo "Contact not found: $name"
    fi
}

function print_contacts() {
    # print all the contacts
    if [ ${#contacts[@]} -eq 0 ]; then
        echo "No contacts."
        return
    fi

    # Print in a stable (sorted) order for readability
    for name in $(printf "%s\n" "${!contacts[@]}" | sort); do
        echo "$name,${contacts[$name]}"
    done

    echo "Total contacts: ${#contacts[@]}"
}

function save_contacts() {
    # Overwrite contacts.txt then append each element as CSV
    : > contacts.txt
    for name in $(printf "%s\n" "${!contacts[@]}" | sort); do
        echo "${name},${contacts[$name]}" >> contacts.txt
    done
    echo "Contacts saved to contacts.txt"
}

function main() {
    read_file

    # Interactive prompt loop
    while true; do
        read -p "Command (add, del, print, save, exit): " cmd
        case "${cmd}" in
            add)
                read -p "Name: " name
                # Allow names with commas by warning user (CSV storage); trim whitespace
                name=$(echo "$name" | xargs)
                read -p "Phone (###-###-####): " phone
                phone=$(echo "$phone" | xargs)
                add_contact "${name}" "${phone}"
                ;;
            del)
                read -p "Name to delete: " name
                name=$(echo "$name" | xargs)
                del_contact "${name}"
                ;;
            print)
                print_contacts
                ;;
            save)
                save_contacts
                ;;
            exit|quit)
                read -p "Save before exit? (y/n): " ans
                if [[ "${ans}" =~ ^[Yy]$ ]]; then
                    save_contacts
                fi
                echo "Goodbye."
                break
                ;;
            *)
                echo "Invalid command: ${cmd}"
                ;;
        esac
    done
}

main
